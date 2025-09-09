import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="column-drop"
export default class extends Controller {
  static values = { columnId: Number }

  allowDrop(e) {
    e.preventDefault() // drop可能化
  }

  async handleDrop(e) {
    e.preventDefault()
    const raw = e.dataTransfer.getData("text/plain")
    if (!raw) return
    const { taskId, fromColumnId } = JSON.parse(raw)
    const toColumnId = this.columnIdValue

    // 同一カラムなら何もしない（今回の要件）
    if (Number(fromColumnId) === Number(toColumnId)) return

    await this.patch(`/tasks/${taskId}/move_to_column`, {
      task: { column_id: toColumnId }
    })
    // 表示更新はモデルのブロードキャストに任せる
  }

  async patch(url, body) {
    const token = document.querySelector("meta[name='csrf-token']")?.content
    await fetch(url, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": token,
        "Accept": "text/vnd.turbo-stream.html, text/html, application/json"
      },
      body: JSON.stringify(body),
      credentials: "same-origin"
    })
  }
}
