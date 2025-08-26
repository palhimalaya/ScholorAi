class TextChunk < ApplicationRecord
  belongs_to :document
  
  has_neighbors :embedding
  
  validates :content, presence: true
  validates :chunk_index, presence: true, uniqueness: { scope: :document_id }
  
  scope :by_similarity, ->(query_embedding, limit = 5) {
    nearest_neighbors(:embedding, query_embedding, distance: "cosine").limit(limit)
  }
  
  def self.search_similar(query_text, project_id = nil, limit = nil)
    limit ||= ENV.fetch('MAX_CONTEXT_CHUNKS', 5).to_i
    
    # This will be implemented with Gemini API to get embeddings
    query_embedding = GeminiService.generate_embedding(query_text)
    return [] if query_embedding.nil? || query_embedding.empty?
    
    chunks = includes(:document)
    chunks = chunks.joins(:document).where(documents: { project_id: project_id }) if project_id
    
    chunks.by_similarity(query_embedding, limit)
  end
end
