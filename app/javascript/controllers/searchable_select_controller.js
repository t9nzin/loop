import { Controller } from "@hotwired/stimulus"
import TomSelect from "tom-select"

// Connects to data-controller="searchable-select"
export default class extends Controller {
  connect() {
    this.select = new TomSelect(this.element, {
      create: false,
      sortField: {
        field: "text",
        direction: "asc"
      },
      placeholder: this.element.dataset.placeholder || "Search...",
      // Show all options, not just first 50
      maxOptions: null,
      // Improve mobile experience
      closeAfterSelect: true,
      // Improve search
      searchField: ['text']
    })
  }

  disconnect() {
    if (this.select) {
      this.select.destroy()
    }
  }
}
