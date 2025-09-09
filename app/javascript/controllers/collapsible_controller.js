import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="collapsible"
export default class extends Controller {
  static targets = ["panel", "label"]
  static values = {
    storageKey: String,
    open: { type: Boolean, default: true },
    showText: String, // 「コメントを表示」
    hideText: String  // 「コメントを隠す」
  }

  connect() {
    const saved = this.storageKeyValue && localStorage.getItem(this.storageKeyValue)
    if (saved === "open")  this.openValue = true
    if (saved === "closed") this.openValue = false
    this.#apply()
  }

  toggle() {
    this.openValue = !this.openValue
    if (this.storageKeyValue) {
      localStorage.setItem(this.storageKeyValue, this.openValue ? "open" : "closed")
    }
    this.#apply()
  }

  #apply() {
    const expanded = this.openValue
    this.panelTargets.forEach(p => {
      if (expanded) { p.removeAttribute("hidden"); p.setAttribute("aria-hidden","false") }
      else          { p.setAttribute("hidden",""); p.setAttribute("aria-hidden","true") }
    })
    // ボタンの aria-expanded を同期（このコントローラー配下のトグルボタン）
    this.element.querySelectorAll('[data-action~="collapsible#toggle"]').forEach(btn => {
      btn.setAttribute("aria-expanded", String(expanded))
    })
    if (this.hasLabelTarget) {
      const show = this.hasShowTextValue ? this.showTextValue : "表示"
      const hide = this.hasHideTextValue ? this.hideTextValue : "非表示"
      this.labelTarget.textContent = expanded ? hide : show
    }
  }
}
