import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "prevButton", "nextButton"]

  connect() {
    this.updateButtons()
    this.containerTarget.addEventListener('scroll', () => this.updateButtons())
  }

  scrollPrev() {
    // Scroll by exactly 4 cards width
    const card = this.containerTarget.querySelector('.flex-none')
    if (card) {
      const cardWidth = card.offsetWidth
      const gap = 24 // gap-6 = 24px
      const scrollAmount = (cardWidth + gap) * 4
      this.containerTarget.scrollBy({
        left: -scrollAmount,
        behavior: 'smooth'
      })
    }
  }

  scrollNext() {
    // Scroll by exactly 4 cards width
    const card = this.containerTarget.querySelector('.flex-none')
    if (card) {
      const cardWidth = card.offsetWidth
      const gap = 24 // gap-6 = 24px
      const scrollAmount = (cardWidth + gap) * 4
      this.containerTarget.scrollBy({
        left: scrollAmount,
        behavior: 'smooth'
      })
    }
  }

  updateButtons() {
    const container = this.containerTarget
    const isAtStart = container.scrollLeft <= 10
    const isAtEnd = container.scrollLeft + container.offsetWidth >= container.scrollWidth - 10

    // Show/hide buttons
    if (this.hasPrevButtonTarget) {
      this.prevButtonTarget.style.display = isAtStart ? 'none' : 'flex'
    }
    if (this.hasNextButtonTarget) {
      this.nextButtonTarget.style.display = isAtEnd ? 'none' : 'flex'
    }
  }
}
