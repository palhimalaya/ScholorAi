import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="file-upload"
export default class extends Controller {
  static targets = ["input", "preview", "submitButton", "progressBar"]

  connect() {
    this.updatePreview()
  }

  inputChanged(event) {
    this.updatePreview()
    this.toggleSubmitButton()
  }

  updatePreview() {
    const file = this.inputTarget.files[0]
    
    if (this.hasPreviewTarget) {
      if (file) {
        this.previewTarget.innerHTML = `
          <div class="flex items-center space-x-3 p-3 bg-gray-50 rounded-lg">
            <div class="flex-shrink-0">
              <svg class="h-8 w-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
              </svg>
            </div>
            <div class="flex-1">
              <p class="text-sm font-medium text-gray-900">${file.name}</p>
              <p class="text-xs text-gray-500">${this.formatFileSize(file.size)}</p>
            </div>
            <div class="flex-shrink-0">
              <button type="button" class="text-gray-400 hover:text-red-500" data-action="click->file-upload#clearFile">
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                </svg>
              </button>
            </div>
          </div>
        `
      } else {
        this.previewTarget.innerHTML = ''
      }
    }
  }

  toggleSubmitButton() {
    if (this.hasSubmitButtonTarget) {
      const hasFile = this.inputTarget.files.length > 0
      this.submitButtonTarget.disabled = !hasFile
      
      if (hasFile) {
        this.submitButtonTarget.classList.remove('opacity-50', 'cursor-not-allowed')
        this.submitButtonTarget.classList.add('hover:bg-blue-700')
      } else {
        this.submitButtonTarget.classList.add('opacity-50', 'cursor-not-allowed')
        this.submitButtonTarget.classList.remove('hover:bg-blue-700')
      }
    }
  }

  clearFile(event) {
    event.preventDefault()
    this.inputTarget.value = ''
    this.updatePreview()
    this.toggleSubmitButton()
  }

  submitStarted() {
    if (this.hasSubmitButtonTarget) {
      this.submitButtonTarget.disabled = true
      this.submitButtonTarget.textContent = 'Uploading...'
    }
  }

  formatFileSize(bytes) {
    if (bytes === 0) return '0 Bytes'
    
    const k = 1024
    const sizes = ['Bytes', 'KB', 'MB', 'GB']
    const i = Math.floor(Math.log(bytes) / Math.log(k))
    
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i]
  }
}
