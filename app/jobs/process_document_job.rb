class ProcessDocumentJob < ApplicationJob
  queue_as :default
  
  def perform(document)
    # Process the document content
    document.process_content!
    
    # Generate embeddings for all text chunks
    document.text_chunks.find_each do |chunk|
      embedding = GeminiService.generate_embedding(chunk.content)
      if embedding
        chunk.update!(embedding: embedding)
      else
        Rails.logger.error "Failed to generate embedding for TextChunk #{chunk.id}"
      end
    end
    
    Rails.logger.info "Successfully processed document #{document.id} with #{document.text_chunks.count} chunks"
  end
end
