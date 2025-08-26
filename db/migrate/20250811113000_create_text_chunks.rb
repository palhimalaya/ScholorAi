class CreateTextChunks < ActiveRecord::Migration[8.0]
  def change
    # Enable pgvector extension
    enable_extension "vector"
    
    create_table :text_chunks do |t|
      t.references :document, null: false, foreign_key: true
      t.text :content, null: false
      t.vector :embedding, limit: 768  # Gemini embeddings are 768 dimensions
      t.integer :chunk_index, null: false
      t.text :metadata, default: "{}"  # JSON metadata for additional info
      
      t.timestamps
      
      t.index [:document_id, :chunk_index], unique: true
      t.index :embedding, using: :hnsw, opclass: :vector_cosine_ops
    end
  end
end
