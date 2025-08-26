class Document < ApplicationRecord
  belongs_to :project
  has_many :text_chunks, dependent: :destroy
  has_one_attached :file
  
  validates :title, presence: true
  validates :document_type, presence: true
  
  enum :document_type, {
    pdf: 'pdf',
    text: 'text',
    transcription: 'transcription',
    video: 'video',
    audio: 'audio'
  }
  
  scope :processed, -> { where(processed: true) }
  scope :unprocessed, -> { where(processed: false) }
  
  after_create :process_document_async
  
  def process_content!
    Rails.logger.info "Processing document #{id} of type #{document_type}"
    
    case document_type
    when 'pdf'
      extract_pdf_content
    when 'text'
      extract_text_content
    when 'transcription'
      chunk_existing_content
    end
    
    update!(processed: true)
    Rails.logger.info "Document #{id} processed successfully with #{text_chunks.count} chunks"
  rescue => e
    Rails.logger.error "Failed to process document #{id}: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    # Don't update processed status if there's an error
  end
  
  def reprocess!
    text_chunks.destroy_all
    update!(processed: false, content: nil)
    process_content!
  end
  
  private
  
  def process_document_async
    ProcessDocumentJob.perform_later(self)
  end
  
  def extract_pdf_content
    return unless file.attached?
    
    # Extract text from PDF using pdf-reader
    reader = PDF::Reader.new(file.download)
    full_text = reader.pages.map(&:text).join("\n")
    
    update!(content: full_text)
    chunk_existing_content
  end
  
  def extract_text_content
    return unless file.attached?
    
    # Read text file content
    full_text = file.download
    
    update!(content: full_text)
    chunk_existing_content
  end
  
  def chunk_existing_content
    return if content.blank?
    
    # Split content into chunks using configurable size
    chunks = split_text_into_chunks(content, ScholarAI::Config.chunk_size)
    
    chunks.each_with_index do |chunk_text, index|
      text_chunks.create!(
        content: chunk_text,
        chunk_index: index
      )
    end
  end
  
  def split_text_into_chunks(text, max_words)
    words = text.split(/\s+/)
    chunks = []
    
    words.each_slice(max_words) do |chunk_words|
      chunks << chunk_words.join(' ')
    end
    
    chunks
  end
end
