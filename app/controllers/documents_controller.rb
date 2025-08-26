class DocumentsController < ApplicationController
  before_action :set_project
  before_action :set_document, only: [:show, :destroy, :reprocess]
  
  def show
    @chunks = @document.text_chunks.order(:chunk_index)
  end
  
  def new
    @document = @project.documents.build
  end
  
  def create
    @document = @project.documents.build(document_params)
    
    if @document.save
      redirect_to [@project, @document], notice: 'Document was successfully uploaded and is being processed.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def create_transcription
    @document = @project.documents.build(
      title: params[:title],
      content: params[:content],
      document_type: 'transcription',
      processed: false
    )
    
    if @document.save
      redirect_to @project, notice: 'Transcription was successfully saved and is being processed.'
    else
      redirect_to @project, alert: 'Failed to save transcription.'
    end
  end
  
  def destroy
    @document.destroy
    redirect_to @project, notice: 'Document was successfully deleted.'
  end
  
  def reprocess
    @document.reprocess!
    redirect_to [@project, @document], notice: 'Document is being reprocessed.'
  end
  
  private
  
  def set_project
    @project = Project.find(params[:project_id])
  end
  
  def set_document
    @document = @project.documents.find(params[:id])
  end
  
  def document_params
    params.require(:document).permit(:title, :document_type, :file)
  end
end
