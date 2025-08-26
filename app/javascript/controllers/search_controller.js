import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="search"
export default class extends Controller {
  static targets = ["form", "input", "results", "submitButton"]
  static values = { 
    searchUrl: String,
    csrfToken: String 
  }

  connect() {
    // Focus on the search input when connected
    if (this.hasInputTarget) {
      this.inputTarget.focus()
    }
  }

  submit(event) {
    event.preventDefault()
    
    const query = this.inputTarget.value.trim()
    if (!query) return

    // Disable submit button and show loading
    this.submitButtonTarget.disabled = true
    this.submitButtonTarget.textContent = 'Searching...'

    // Show loading in results
    if (this.hasResultsTarget) {
      this.resultsTarget.innerHTML = `
        <div class="mt-6 border-t border-gray-200 pt-6">
          <div class="flex items-center justify-center">
            <div class="animate-spin rounded-full h-6 w-6 border-b-2 border-blue-600"></div>
            <span class="ml-2 text-sm text-gray-600">Searching...</span>
          </div>
        </div>
      `
    }

    // Create form data
    const formData = new FormData(this.formTarget)
    
    // Send AJAX request
    fetch(this.searchUrlValue + '?' + new URLSearchParams(formData), {
      method: 'GET',
      headers: {
        'X-CSRF-Token': this.csrfTokenValue,
        'Accept': 'application/json'
      }
    })
    .then(response => response.json())
    .then(data => {
      // Update results with AI response and search results
      if (this.hasResultsTarget) {
        let resultsHtml = '<div class="mt-6 border-t border-gray-200 pt-6">'
        
        if (data.ai_response) {
          resultsHtml += `
            <h3 class="text-sm font-medium text-gray-900 mb-3">AI Response:</h3>
            <div class="bg-blue-50 rounded-lg p-4 mb-4">
              <p class="text-sm text-gray-700">${data.ai_response}</p>
            </div>
          `
        }
        
        if (data.results && data.results.length > 0) {
          resultsHtml += `
            <h4 class="text-xs font-medium text-gray-500 uppercase tracking-wider mb-2">Related Content:</h4>
            <div class="space-y-3">
          `
          data.results.forEach(chunk => {
            resultsHtml += `
              <div class="bg-gray-50 rounded-lg p-3">
                <p class="text-xs text-gray-500 mb-1">From: ${chunk.document ? chunk.document.title : 'Unknown'}</p>
                <p class="text-sm text-gray-700">${chunk.content.substring(0, 150)}...</p>
              </div>
            `
          })
          resultsHtml += '</div>'
        } else {
          resultsHtml += '<p class="text-sm text-gray-500">No relevant content found.</p>'
        }
        
        resultsHtml += '</div>'
        this.resultsTarget.innerHTML = resultsHtml
      }
    })
    .catch(error => {
      console.error('Search error:', error)
      if (this.hasResultsTarget) {
        this.resultsTarget.innerHTML = '<div class="mt-6 border-t border-gray-200 pt-6"><p class="text-sm text-red-600">Error performing search. Please try again.</p></div>'
      }
    })
    .finally(() => {
      this.submitButtonTarget.disabled = false
      this.submitButtonTarget.textContent = 'Search'
    })
  }
}
