import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="ranking-limit"
export default class extends Controller {
  static targets = ["list", "range", "valueLabel"]
  static values  = { min: Number, max: Number, storageKey: String }

  connect() {
    this._min = this.hasMinValue ? this.minValue : 3
    this._max = this.hasMaxValue ? this.maxValue : 10
    this._key = this.hasStorageKeyValue ? this.storageKeyValue : "ranking/topN"

    const saved = parseInt(localStorage.getItem(this._key) || "", 10)
    this._value = Number.isFinite(saved) ? this._clamp(saved) : this._min

    // 初期反映
    this._syncRangeUIs()
    this._syncLabels()
    this._applyLimitToAll()

    // Turbo Streamで中身が差し替わっても再適用
    this._observers = this.listTargets.map(list => {
      const ob = new MutationObserver(() => this._applyLimitTo(list))
      ob.observe(list, { childList: true })
      return ob
    })
  }

  disconnect() {
    if (this._observers) this._observers.forEach(ob => ob.disconnect())
  }

  change(event) {
    const v = parseInt(event.currentTarget.value, 10)
    this._value = this._clamp(v)
    localStorage.setItem(this._key, String(this._value))
    this._syncRangeUIs()
    this._syncLabels()
    this._applyLimitToAll()
  }

  // --- private ---
  _applyLimitToAll() {
    this.listTargets.forEach(list => this._applyLimitTo(list))
  }

  _applyLimitTo(listEl) {
    const items = Array.from(listEl.children)
    items.forEach((el, idx) => {
      if (idx < this._value) el.classList.remove("hidden")
      else el.classList.add("hidden")
    })
  }

  _syncLabels() {
    this.valueLabelTargets.forEach(el => (el.textContent = this._value))
  }

  _syncRangeUIs() {
    this.rangeTargets.forEach(r => {
      r.min = String(this._min)
      r.max = String(this._max)
      r.value = String(this._value)
    })
  }

  _clamp(n) {
    return Math.max(this._min, Math.min(this._max, n))
  }
}
