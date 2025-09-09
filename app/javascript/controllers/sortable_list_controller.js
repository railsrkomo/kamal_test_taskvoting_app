import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

// Connects to data-controller="sortable-list"
export default class extends Controller {
static values = { columnId: Number, reorderUrl: String }

  connect() {
    // 同一UL内の並び替えのみ許可（カラム間移動は従来ロジックのまま）
    this.sortable = Sortable.create(this.element, {
      animation: 150,
      draggable: "turbo-frame",
      handle: "[data-sortable-handle]",
      group: { name: `col-${this.columnIdValue}`, pull: false, put: false },
      onEnd: (evt) => this.reorderIfChanged(evt)
    })
  }

  disconnect() { this.sortable?.destroy() }

  reorderIfChanged(evt) {
    if (evt.oldIndex === evt.newIndex) return

    const frames = Array.from(this.element.querySelectorAll(":scope > turbo-frame"))
    const ids = frames.map(fr => {
      const li = fr.querySelector("li[id^='task_']")
      return li ? Number(li.id.replace("task_", "")) : null
    }).filter(Boolean)

    this.patch(this.reorderUrlValue, { ordered_ids: ids })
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
