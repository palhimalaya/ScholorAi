class GeminiService
  include HTTParty
  base_uri 'https://generativelanguage.googleapis.com'
  
  def self.generate_text(prompt, context = [])
    return "Please set GEMINI_API_KEY environment variable" unless ScholarAI::Config.api_configured?
    
    body = {
      contents: build_contents(prompt, context),
      generationConfig: {
        temperature: ScholarAI::Config.temperature,
        maxOutputTokens: ScholarAI::Config.max_response_tokens
      }
    }
    
    response = post(
      "/v1beta/models/gemini-2.0-flash:generateContent?key=#{ScholarAI::Config.gemini_api_key}",
      body: body.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
    
    handle_response(response)
  end
  
  def self.generate_embedding(text)
    return nil unless ScholarAI::Config.api_configured?
    
    body = {
      model: "models/text-embedding-004",
      content: {
        parts: [{ text: text }]
      }
    }
    
    response = post(
      "/v1beta/models/text-embedding-004:embedContent?key=#{ScholarAI::Config.gemini_api_key}",
      body: body.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
    
    if response.success?
      response.dig('embedding', 'values')
    else
      Rails.logger.error "Gemini embedding error: #{response.body}"
      nil
    end
  end
  
  def self.chat_with_context(question, project_id = nil)
    # Get relevant context from vector search
    relevant_chunks = if project_id
      TextChunk.search_similar(question, project_id, ScholarAI::Config.max_context_chunks)
    else
      TextChunk.search_similar(question, nil, ScholarAI::Config.max_context_chunks)
    end
    
    context = relevant_chunks.map do |chunk|
      {
        content: chunk.content,
        source: chunk.document.title,
        project: chunk.document.project.name
      }
    end
    
    prompt = build_rag_prompt(question, context)
    generate_text(prompt, context)
  end
  
  private
  
  def self.build_contents(prompt, context)
    contents = []
    
    if context.any?
      context_text = context.map { |c| "Source: #{c[:source]}\n#{c[:content]}" }.join("\n\n")
      contents << {
        role: "user",
        parts: [{ text: "Context information:\n#{context_text}" }]
      }
    end
    
    contents << {
      role: "user",
      parts: [{ text: prompt }]
    }
    
    contents
  end
  
  def self.build_rag_prompt(question, context)
    if context.any?
      context_text = context.map { |c| "#{c[:content]}" }.join("\n\n")
      
      <<~PROMPT
        You are a helpful AI chatbot for students. Answer the question using the provided context along with your knowledge.
        
        Context from uploaded documents:
        #{context_text}
        
        Question: #{question}
        
        Instructions:
        - Give a concise, direct answer (2-3 sentences maximum)
        - Combine context information with your knowledge
        - Use simple, conversational language like a chatbot
        - No markdown formatting, bullet points, or special formatting
        - Don't mention the context or documents
        - Be helpful but brief
      PROMPT
    else
      "I don't have any relevant documents uploaded yet. Please upload some documents related to your question so I can provide a more accurate answer based on your materials."
    end
  end
  
  def self.handle_response(response)
    if response.success?
      candidates = response.dig('candidates')
      if candidates&.any?
        content = candidates.first.dig('content', 'parts', 0, 'text')
        content || "Sorry, I couldn't generate a response."
      else
        "Sorry, I couldn't generate a response."
      end
    else
      Rails.logger.error "Gemini API error: #{response.body}"
      "Sorry, there was an error processing your request."
    end
  end
end
