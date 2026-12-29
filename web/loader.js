// Boots the browser host against the zero-import Wasm app.
import { revealCrawlableSummary, start } from './host.js'

function reportStartupError(err) {
  const errorEl = document.getElementById('error')
  if (errorEl) {
    errorEl.hidden = false
    errorEl.textContent = err?.message ?? String(err)
  }
  const status = document.getElementById('status')
  if (status) status.textContent = 'Preview unavailable'
}

const params = new URLSearchParams(location.search)
const wasm = params.get('wasm') || '/app.wasm'

start({ wasm }).catch(err => {
  revealCrawlableSummary()
  reportStartupError(err)
})
