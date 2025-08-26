# Configuration for ScholarAI RAG Chatbot
Rails.application.configure do
  # Gemini API Configuration
  config.gemini_api_key = ENV['GEMINI_API_KEY']
  
  # Vector Database Settings
  config.vector_dimension = ENV.fetch('VECTOR_DIMENSION', 768).to_i
  config.chunk_size = ENV.fetch('CHUNK_SIZE', 500).to_i
  config.similarity_threshold = ENV.fetch('SIMILARITY_THRESHOLD', 0.7).to_f
  
  # File Upload Settings
  config.max_file_size = ENV.fetch('MAX_FILE_SIZE', 10.megabytes).to_i
  config.allowed_file_types = ENV.fetch('ALLOWED_FILE_TYPES', 'pdf,txt,docx').split(',')
  
  # Chat Settings
  config.max_context_chunks = ENV.fetch('MAX_CONTEXT_CHUNKS', 5).to_i
  config.max_response_tokens = ENV.fetch('MAX_RESPONSE_TOKENS', 1000).to_i
  config.temperature = ENV.fetch('TEMPERATURE', 0.7).to_f
end

# Validate required environment variables
unless Rails.env.test?
  required_env_vars = %w[GEMINI_API_KEY DATABASE_USERNAME DATABASE_PASSWORD]
  missing_vars = required_env_vars.select { |var| ENV[var].blank? }
  
  if missing_vars.any?
    puts "⚠️  Warning: Missing required environment variables: #{missing_vars.join(', ')}"
    puts "Please check your .env file and ensure all required variables are set."
  end
end
