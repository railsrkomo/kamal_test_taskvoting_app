import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="task-drag"
export default class extends Controller {
  static values = { taskId: Number, columnId: Number }

  start(e) {
    const data = JSON.stringify({
      taskId: this.taskIdValue,
      fromColumnId: this.columnIdValue
    })
    e.dataTransfer.setData("text/plain", data)
    e.dataTransfer.effectAllowed = "move"
    this.element.classList.add("dragging")
  }

  end() {
    this.element.classList.remove("dragging")
  }
}
