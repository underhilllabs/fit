import { Controller } from "@hotwired/stimulus"

// Toggles between light and dark themes and persists the choice.
// The initial theme is applied synchronously by an inline script in
// <head> (see layouts/application.html.erb) to avoid a flash of the
// wrong theme; this controller only needs to handle the click.
export default class extends Controller {
  toggle() {
    const next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark"
    document.documentElement.setAttribute("data-theme", next)
    localStorage.setItem("theme", next)
  }
}
