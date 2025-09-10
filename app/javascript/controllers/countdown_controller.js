import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="countdown"
export default class extends Controller {
  static targets = ["time"]
  static values = { deadline: String }

  connect() {
    this.deadlineDate = new Date(this.deadlineValue)
    this.update()
    this.timer = setInterval(() => this.update(), 1000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  update() {
    const now = new Date()
    const diff = Math.max((this.deadlineDate - now) / 1000, 0)
    const hours = Math.floor(diff / 3600)
    const minutes = Math.floor((diff % 3600) / 60)
    const seconds = Math.floor(diff % 60)
    this.timeTarget.textContent = `${hours}時間 ${minutes}分 ${seconds}秒`
  }
}
