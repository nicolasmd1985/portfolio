import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["conversations", "feed", "input", "submitBtn", "statusBanner", "convCount", "syncIndicator"]
  static values = {
    pollUrl: String,
    replyUrl: String,
    inboxUrl: String,
    selectedWaId: String,
    bookingUrl: String
  }

  connect() {
    this.baseTitle = document.title
    this.lastRenderKey = ""
    this.lastInboundMaxId = this.extractMaxInboundId()
    this.scrollToBottom()

    this.handleVisibility = this.onVisibilityChange.bind(this)
    document.addEventListener("visibilitychange", this.handleVisibility)
    this.startPolling()
  }

  disconnect() {
    this.stopPolling()
    document.removeEventListener("visibilitychange", this.handleVisibility)
  }

  startPolling() {
    this.stopPolling()
    this.timer = setInterval(() => this.poll(), 3000)
  }

  stopPolling() {
    if (this.timer) {
      clearInterval(this.timer)
      this.timer = null
    }
  }

  onVisibilityChange() {
    if (document.hidden) {
      this.stopPolling()
    } else {
      document.title = this.baseTitle
      this.poll()
      this.startPolling()
    }
  }

  extractMaxInboundId() {
    if (!this.hasFeedTarget) return 0
    const nodes = this.feedTarget.querySelectorAll("[data-msg-direction='inbound']")
    let maxId = 0
    nodes.forEach(n => {
      const id = parseInt(n.dataset.msgId || "0", 10)
      if (id > maxId) maxId = id
    })
    return maxId
  }

  async poll() {
    if (!this.pollUrlValue) return
    try {
      const url = new URL(this.pollUrlValue, window.location.origin)
      if (this.selectedWaIdValue) url.searchParams.set("wa_id", this.selectedWaIdValue)

      const resp = await fetch(url.toString(), {
        headers: { "Accept": "application/json" },
        credentials: "same-origin"
      })
      if (resp.status === 401 || resp.redirected) {
        window.location.reload()
        return
      }
      if (!resp.ok) return

      const data = await resp.json()
      const key = JSON.stringify({
        s: data.selected_wa_id,
        c: data.conversations.map(c => [c.wa_id, c.last_id, c.window_open]),
        m: data.messages.map(m => [m.id, m.status])
      })

      if (key === this.lastRenderKey) return
      this.lastRenderKey = key

      // If no conversation was selected yet and one just arrived, select it automatically
      if (!this.selectedWaIdValue && data.selected_wa_id) {
        window.location.href = `${this.inboxUrlValue}?wa_id=${encodeURIComponent(data.selected_wa_id)}`
        return
      }

      this.renderConversations(data.conversations)
      this.renderMessages(data.messages)
    } catch (_err) {
      // Keep polling silently on transient network drops
    }
  }

  async sendReply(event) {
    event.preventDefault()
    if (!this.hasInputTarget || !this.selectedWaIdValue) return

    const body = this.inputTarget.value.trim()
    if (!body) return

    this.setSending(true)
    this.clearBanner()

    try {
      const csrf = document.querySelector("meta[name='csrf-token']")?.getAttribute("content") || ""
      const resp = await fetch(this.replyUrlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "X-CSRF-Token": csrf
        },
        credentials: "same-origin",
        body: JSON.stringify({ wa_id: this.selectedWaIdValue, body })
      })

      const data = await resp.json()
      if (data.ok) {
        this.inputTarget.value = ""
        this.inputTarget.focus()
        await this.poll()
      } else {
        this.showBanner("error", `Meta API error: ${data.error || "Failed to send message"}`)
        await this.poll()
      }
    } catch (_err) {
      this.showBanner("error", "Network error while sending reply. Please retry.")
    } finally {
      this.setSending(false)
    }
  }

  handleKeydown(event) {
    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault()
      this.sendReply(event)
    }
  }

  insertBookingLink() {
    if (!this.hasInputTarget) return
    const current = this.inputTarget.value
    this.inputTarget.value = (current ? `${current}\n` : "") + this.bookingUrlValue
    this.inputTarget.focus()
  }

  renderConversations(conversations) {
    if (this.hasConvCountTarget) {
      this.convCountTarget.textContent = `Conversations (${conversations.length})`
    }
    if (!this.hasConversationsTarget) return

    if (!conversations.length) return

    this.conversationsTarget.innerHTML = conversations.map(conv => {
      const active = conv.wa_id === this.selectedWaIdValue
      const activeCls = active ? "bg-teal-500/15 border-l-4 border-teal-400" : "hover:bg-gray-800/60"
      const badge = conv.window_open
        ? `<span class="text-[10px] px-1.5 py-0.5 rounded bg-emerald-500/15 text-emerald-400 font-mono shrink-0">24h</span>`
        : ""
      const prefix = conv.last_outbound ? "You: " : ""
      return `
        <a href="${this.inboxUrlValue}?wa_id=${encodeURIComponent(conv.wa_id)}" class="block px-4 py-3.5 transition-colors ${activeCls}">
          <div class="flex items-center justify-between gap-2 mb-1">
            <span class="font-semibold text-sm text-white truncate">${this.escapeHtml(conv.name)}</span>
            <span class="text-[10px] font-mono text-gray-500 shrink-0">${this.escapeHtml(conv.last_time)}</span>
          </div>
          <div class="flex items-center justify-between gap-2">
            <p class="text-xs text-gray-400 truncate">${prefix}${this.escapeHtml(conv.last_body)}</p>
            ${badge}
          </div>
          <div class="text-[11px] font-mono text-gray-500 mt-1">+${this.escapeHtml(conv.wa_id)}</div>
        </a>
      `
    }).join("")
  }

  renderMessages(messages) {
    if (!this.hasFeedTarget) return

    const wasNearBottom = (this.feedTarget.scrollHeight - this.feedTarget.scrollTop - this.feedTarget.clientHeight) < 80

    let newInboundArrived = false
    messages.forEach(m => {
      if (m.direction === "inbound" && m.id > this.lastInboundMaxId) {
        this.lastInboundMaxId = m.id
        newInboundArrived = true
      }
    })

    this.feedTarget.innerHTML = messages.map(msg => {
      const isOut = msg.direction === "outbound"
      const align = isOut ? "justify-end" : "justify-start"
      const bubbleCls = isOut
        ? "bg-teal-700/80 text-white rounded-br-sm border border-teal-500/30"
        : "bg-gray-800 text-gray-100 rounded-bl-sm border border-white/10"
      const nameCls = isOut ? "text-teal-200" : "text-teal-400"
      const timeCls = isOut ? "text-teal-200/80" : "text-gray-400"

      let statusHtml = ""
      if (isOut) {
        if (msg.status === "read") statusHtml = `<span class="text-sky-300" title="Read">✓✓</span>`
        else if (msg.status === "delivered") statusHtml = `<span title="Delivered">✓✓</span>`
        else if (msg.status === "sent") statusHtml = `<span title="Sent">✓</span>`
        else if (msg.status === "failed") statusHtml = `<span class="text-rose-300 font-bold">⚠ Failed</span>`
      }

      const errorHtml = (msg.status === "failed" && msg.error_detail)
        ? `<div class="mt-1.5 pt-1.5 border-t border-rose-400/30 text-[11px] font-mono text-rose-200 break-all">${this.escapeHtml(msg.error_detail)}</div>`
        : ""

      return `
        <div class="flex ${align}" data-msg-id="${msg.id}" data-msg-direction="${msg.direction}">
          <div class="max-w-[85%] sm:max-w-[75%] rounded-2xl px-4 py-2.5 text-sm shadow ${bubbleCls}">
            <div class="text-[11px] font-semibold mb-1 ${nameCls}">${this.escapeHtml(msg.sender_name)}</div>
            <div class="whitespace-pre-wrap break-words leading-relaxed">${this.escapeHtml(msg.body)}</div>
            <div class="mt-1.5 flex items-center justify-end gap-2 text-[10px] font-mono ${timeCls}">
              <span>${this.escapeHtml(msg.time)}</span>
              ${statusHtml}
            </div>
            ${errorHtml}
          </div>
        </div>
      `
    }).join("")

    if (wasNearBottom || newInboundArrived) {
      this.scrollToBottom()
    }

    if (newInboundArrived) {
      this.playChime()
      if (document.hidden) {
        document.title = `● New Message — ${this.baseTitle}`
      }
    }
  }

  setSending(sending) {
    if (this.hasSubmitBtnTarget) {
      this.submitBtnTarget.disabled = sending
      this.submitBtnTarget.classList.toggle("opacity-60", sending)
    }
  }

  showBanner(type, message) {
    if (!this.hasStatusBannerTarget) return
    const cls = type === "error"
      ? "bg-rose-500/10 border-rose-500/30 text-rose-300"
      : "bg-emerald-500/10 border-emerald-500/30 text-emerald-300"
    this.statusBannerTarget.className = `mb-4 px-4 py-3 rounded-xl border text-sm flex items-center gap-2 ${cls}`
    this.statusBannerTarget.innerHTML = `<i class="mdi mdi-alert-circle text-lg"></i><span>${this.escapeHtml(message)}</span>`
  }

  clearBanner() {
    if (!this.hasStatusBannerTarget) return
    this.statusBannerTarget.className = "hidden"
    this.statusBannerTarget.innerHTML = ""
  }

  scrollToBottom() {
    if (this.hasFeedTarget) {
      this.feedTarget.scrollTop = this.feedTarget.scrollHeight
    }
  }

  playChime() {
    try {
      const AudioCtx = window.AudioContext || window.webkitAudioContext
      if (!AudioCtx) return
      const ctx = new AudioCtx()
      const osc = ctx.createOscillator()
      const gain = ctx.createGain()
      osc.type = "sine"
      osc.frequency.setValueAtTime(880, ctx.currentTime)
      gain.gain.setValueAtTime(0.06, ctx.currentTime)
      gain.gain.exponentialRampToValueAtTime(0.0001, ctx.currentTime + 0.18)
      osc.connect(gain)
      gain.connect(ctx.destination)
      osc.start()
      osc.stop(ctx.currentTime + 0.18)
    } catch (_e) {
      // Ignore browser autoplay restrictions before user interaction
    }
  }

  escapeHtml(str) {
    return String(str ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;")
  }
}
