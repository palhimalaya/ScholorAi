class ProjectsController < ApplicationController
  before_action :set_project, only: [:show, :edit, :update, :destroy]
  
  def index
    @projects = Project.all.includes(:documents)
  end
  
  def show
    @documents = @project.documents.includes(:text_chunks)
    @new_document = Document.new
  end
  
  def new
    @project = Project.new
  end
  
  def create
    @project = Project.new(project_params)
    
    if @project.save
      redirect_to @project, notice: 'Project was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @project.update(project_params)
      redirect_to @project, notice: 'Project was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @project.destroy
    redirect_to projects_url, notice: 'Project was successfully deleted.'
  end
  
  def search
    @project = Project.find(params[:id])
    @query = params[:q]
    
    if @query.present?
      @results = @project.search_content(@query)
      @ai_response = GeminiService.chat_with_context(@query, @project.id)
    else
      @results = []
      @ai_response = nil
    end
    
    respond_to do |format|
      format.html { render :search }
      format.json { 
        render json: { 
          ai_response: @ai_response, 
          results: @results.map { |chunk| 
            { 
              content: chunk.content, 
              document: { 
                title: chunk.document.title 
              } 
            } 
          } 
        } 
      }
    end
  end
  
  private
  
  def set_project
    @project = Project.find(params[:id])
  end
  
  def project_params
    params.require(:project).permit(:name, :description)
  end
end
