class Project < ApplicationRecord
  has_many :documents, dependent: :destroy
  has_many :text_chunks, through: :documents
  
  validates :name, presence: true
  
  def search_content(query)
    TextChunk.search_similar(query, id)
  end
end
