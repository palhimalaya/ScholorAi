class ChatController < ApplicationController
  def index
    @projects = Project.all
  end
  
  def ask
    @query = params[:q]
    @project_id = params[:project_id]
    
    if @query.present?
      @response = GeminiService.chat_with_context(@query, @project_id)
      @relevant_chunks = if @project_id.present?
        TextChunk.search_similar(@query, @project_id, 3)
      else
        TextChunk.search_similar(@query, nil, 3)
      end
    else
      @response = "Please provide a question."
      @relevant_chunks = []
    end
    
    respond_to do |format|
      format.html
      format.json { render json: { response: @response, sources: @relevant_chunks } }
    end
  end
end
