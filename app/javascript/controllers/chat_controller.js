import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="chat"
export default class extends Controller {
  static targets = ["form", "input", "messages", "sendButton"]
  static values = { 
    askUrl: String,
    csrfToken: String 
  }

  connect() {
    this.inputTarget.focus()
  }

  submit(event) {
    event.preventDefault()
    
    const question = this.inputTarget.value.trim()
    if (!question) return

    // Add user message to chat
    this.addMessage(question, 'user')
    
    // Create form data BEFORE clearing the input
    const formData = new FormData(this.formTarget)
    
    // Clear input and disable send button
    this.inputTarget.value = ''
    this.sendButtonTarget.disabled = true
    this.sendButtonTarget.textContent = 'Sending...'

    // Add loading message
    const loadingId = this.addMessage('Thinking...', 'ai', true)

    // Send request
    fetch(this.askUrlValue, {
      method: 'POST',
      body: formData,
      headers: {
        'X-CSRF-Token': this.csrfTokenValue,
        'Accept': 'application/json'
      }
    })
    .then(response => response.json())
    .then(data => {
      // Remove loading message
      document.getElementById(loadingId).remove()
      console.log('AI Response:', data)
      // Add AI response
      this.addMessage(data.response || 'Sorry, I could not process your request.', 'ai')
      
      // Add sources if available
      if (data.sources && data.sources.length > 0) {
        this.addSources(data.sources)
      }
    })
    .catch(error => {
      console.error('Error:', error)
      document.getElementById(loadingId).remove()
      this.addMessage('Sorry, there was an error processing your request.', 'ai')
    })
    .finally(() => {
      this.sendButtonTarget.disabled = false
      this.sendButtonTarget.textContent = 'Send'
      this.inputTarget.focus()
    })
  }

  addMessage(content, sender, isLoading = false) {
    const messageId = 'msg-' + Date.now()
    const isUser = sender === 'user'
    
    const messageHtml = `
      <div id="${messageId}" class="flex items-start ${isUser ? 'justify-end' : ''}">
        ${!isUser ? `
          <div class="flex-shrink-0">
            <div class="h-8 w-8 bg-blue-600 rounded-full flex items-center justify-center">
              <span class="text-white text-sm font-medium">AI</span>
            </div>
          </div>
        ` : ''}
        <div class="${isUser ? 'mr-3' : 'ml-3'} flex-1 ${isUser ? 'flex justify-end' : ''}">
          <div class="${isUser ? 'bg-blue-600 text-white' : 'bg-gray-100'} rounded-lg px-4 py-2 max-w-xs lg:max-w-md">
            <p class="text-sm ${isUser ? 'text-white' : 'text-gray-700'}">${content}</p>
          </div>
        </div>
        ${isUser ? `
          <div class="flex-shrink-0">
            <div class="h-8 w-8 bg-gray-600 rounded-full flex items-center justify-center">
              <span class="text-white text-sm font-medium">You</span>
            </div>
          </div>
        ` : ''}
      </div>
    `
    
    this.messagesTarget.insertAdjacentHTML('beforeend', messageHtml)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
    
    return messageId
  }

  addSources(sources) {
    const sourcesHtml = sources.map(source => `
      <div class="bg-gray-50 rounded-lg p-3 mt-2">
        <p class="text-xs text-gray-500 mb-1">From: ${source.document ? source.document.title : 'Unknown'}</p>
        <p class="text-sm text-gray-700">${source.content.substring(0, 150)}...</p>
      </div>
    `).join('')

    const sourcesMessage = `
      <div class="flex items-start">
        <div class="flex-shrink-0">
          <div class="h-8 w-8 bg-green-600 rounded-full flex items-center justify-center">
            <span class="text-white text-sm font-medium">📚</span>
          </div>
        </div>
        <div class="ml-3 flex-1">
          <div class="bg-green-50 rounded-lg px-4 py-2">
            <p class="text-sm font-medium text-green-800 mb-2">Sources:</p>
            ${sourcesHtml}
          </div>
        </div>
      </div>
    `
    
    this.messagesTarget.insertAdjacentHTML('beforeend', sourcesMessage)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }
}
