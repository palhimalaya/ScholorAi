module ScholarAI
  class Config
    class << self
      def gemini_api_key
        ENV['GEMINI_API_KEY']
      end
      
      def vector_dimension
        ENV.fetch('VECTOR_DIMENSION', 768).to_i
      end
      
      def chunk_size
        ENV.fetch('CHUNK_SIZE', 500).to_i
      end
      
      def similarity_threshold
        ENV.fetch('SIMILARITY_THRESHOLD', 0.7).to_f
      end
      
      def max_file_size
        ENV.fetch('MAX_FILE_SIZE', 10.megabytes).to_i
      end
      
      def allowed_file_types
        ENV.fetch('ALLOWED_FILE_TYPES', 'pdf,txt,docx').split(',')
      end
      
      def max_context_chunks
        ENV.fetch('MAX_CONTEXT_CHUNKS', 5).to_i
      end
      
      def max_response_tokens
        ENV.fetch('MAX_RESPONSE_TOKENS', 1000).to_i
      end
      
      def temperature
        ENV.fetch('TEMPERATURE', 0.7).to_f
      end
      
      def api_configured?
        gemini_api_key.present?
      end
      
      def database_configured?
        ENV['DATABASE_USERNAME'].present? && ENV['DATABASE_PASSWORD'].present?
      end
    end
  end
end
