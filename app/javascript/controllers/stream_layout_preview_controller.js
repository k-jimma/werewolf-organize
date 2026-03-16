import { Controller } from "@hotwired/stimulus"

const SPACE_SCALE = {
  sm: "0.75rem",
  md: "1rem",
  lg: "1.5rem"
}

const RADIUS_SCALE = {
  sm: "0.5rem",
  md: "1rem",
  lg: "1.5rem"
}

const HEIGHT_SCALE = {
  sm: "8rem",
  md: "10rem",
  lg: "12rem"
}

const FONT_SCALE = {
  sm: "0.875rem",
  md: "1rem",
  lg: "1.25rem",
  xl: "1.5rem"
}

const PANEL_WIDTH_SCALE = {
  sm: "16rem",
  md: "20rem",
  lg: "24rem"
}

const MAIN_WIDTH_SCALE = {
  lg: "64rem",
  xl: "80rem",
  full: "100%"
}

export default class extends Controller {
  static targets = ["form", "preview"]

  connect() {
    this.preview()
  }

  preview() {
    if (!this.hasFormTarget || !this.hasPreviewTarget) return

    const values = this.readValues()
    this.applyClasses(values)
    this.applyCssVariables(values)
  }

  readValues() {
    const formData = new FormData(this.formTarget)
    const value = (key, fallback = "") => formData.get(key) || fallback

    return {
      showCurrentDay: value("show_current_day", "true") === "true",
      showMyRole: value("show_my_role", "true") === "true",
      eventPanelPosition: value("event_panel_position", "side"),
      claimCardColumns: value("claim_card_columns", "2"),
      headerAlign: value("header_align", "between"),
      cardGap: value("card_gap", "md"),
      daySectionGap: value("day_section_gap", "md"),
      cardPadding: value("card_padding", "md"),
      cardRadius: value("card_radius", "md"),
      cardMinHeight: value("card_min_height", "md"),
      titleFontSize: value("title_font_size", "lg"),
      metaFontSize: value("meta_font_size", "md"),
      resultFontSize: value("result_font_size", "lg"),
      eventPanelWidth: value("event_panel_width", "md"),
      mainMaxWidth: value("main_max_width", "xl")
    }
  }

  applyClasses(values) {
    const baseClass = "stream-view"
    const classNames = [
      baseClass,
      `${baseClass}--events-${values.eventPanelPosition}`,
      `${baseClass}--cols-${values.claimCardColumns}`,
      `${baseClass}--header-${values.headerAlign}`
    ]

    if (!values.showCurrentDay) classNames.push(`${baseClass}--hide-current-day`)
    if (!values.showMyRole) classNames.push(`${baseClass}--hide-my-role`)

    const existing = Array.from(this.previewTarget.classList).filter((name) => !name.startsWith("stream-view--"))
    this.previewTarget.className = [...existing, ...classNames.filter((name) => name !== "stream-view")].join(" ")
    if (!this.previewTarget.classList.contains(baseClass)) {
      this.previewTarget.classList.add(baseClass)
    }
  }

  applyCssVariables(values) {
    this.previewTarget.style.setProperty("--stream-card-gap", SPACE_SCALE[values.cardGap])
    this.previewTarget.style.setProperty("--stream-day-section-gap", SPACE_SCALE[values.daySectionGap])
    this.previewTarget.style.setProperty("--stream-card-padding", SPACE_SCALE[values.cardPadding])
    this.previewTarget.style.setProperty("--stream-card-radius", RADIUS_SCALE[values.cardRadius])
    this.previewTarget.style.setProperty("--stream-card-min-height", HEIGHT_SCALE[values.cardMinHeight])
    this.previewTarget.style.setProperty("--stream-title-font-size", FONT_SCALE[values.titleFontSize])
    this.previewTarget.style.setProperty("--stream-meta-font-size", FONT_SCALE[values.metaFontSize])
    this.previewTarget.style.setProperty("--stream-result-font-size", FONT_SCALE[values.resultFontSize])
    this.previewTarget.style.setProperty("--stream-event-panel-width", PANEL_WIDTH_SCALE[values.eventPanelWidth])
    this.previewTarget.style.setProperty("--stream-main-max-width", MAIN_WIDTH_SCALE[values.mainMaxWidth])
  }
}
