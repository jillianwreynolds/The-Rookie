# card --------------------------------------------------------------------

card_css <- glue(
  "
  .card-header {
    background: {{teal}};
    color: white;
  }
  .card {
      border-radius: var(--bs-border-radius-lg);
  }
  .card-dark .card-header {
    background: {{dark_teal}} !important;
    color: white;
  }
  .card-dark .card-body {
    background: {{dark_teal2}} !important;
  }
  .borderless-card {
    --bs-border-color-translucent: white
  }
  ",
  .open = "{{",
  .close = "}}"
)

# nav card ----------------------------------------------------------------

nav_card_css <- glue(
  "
  .bslib-navs-card-title {
    background: {{teal}};
    color: white;
  }
  .card-header-pills .nav-link {
    --bs-nav-link-color: {{dark_teal}};
    --bs-nav-link-hover-color: {{teal}};
    background-color: {{light_green}};
  }
  .card-header-pills .nav-link.active {
    background-color: {{dark_teal}};
    --bs-nav-pills-link-active-color: white;
  }
  .navset_navset_card .card-header {
    background: {{teal2}};
    color: {{dark_teal}};
  }
  .navset_navset_card .card-header-pills .nav-link {
    --bs-nav-link-color: {{dark_teal}};
    --bs-nav-link-hover-color: {{teal}};
    background-color: {{light_green}};
  }
  .navset_navset_card .card-header-pills .nav-link.active {
    background-color: {{dark_teal}};
    --bs-nav-pills-link-active-color: white;
  }
  
  ",
  .open = "{{",
  .close = "}}"
)

# value box ---------------------------------------------------------------

value_box_css <- glue(
  "
  .bslib-value-box {
  color: {{dark_teal}} !important;
  }
  .vb-dark_teal {
    background-color: {{dark_teal}} !important;
    color: {{yellow}} !important;
  }
  .vb-teal {
    background-color: {{teal}} !important;
    color: white !important;
  }
  /* VALUE FIRST */
  .value-first .value-box-area {
    display: flex;
    flex-direction: column;
  }
  .value-first .value-box-value {
    order: -1;
    font-size: 3rem;
  }
  .value-first .value-box-title {
    order: 0;
  }
  .bigger-value .value-box-value {
    font-size: 3rem;
  }
  ",
  .open = "{{",
  .close = "}}"
)

# button ------------------------------------------------------------------

button_css <- glue(
  "
  .btn-reset {
    background-color: {{teal2}};
    border-color: var(--bs-border-color);
    color: {{dark_teal}};
  }
  .btn-reset:hover {
    background-color: {{yellow}};
    border-color: {{dark_teal}};
    color: {{dark_teal}};
  }
  #tf_idf_plot_new_sample {
  border-color: {{dark_teal}};
  }
  ",
  .open = "{{",
  .close = "}}"
)

# slider ------------------------------------------------------------------

slider_css <- glue(
  "
  .irs-grid-pol.small { height: 0px; }
  .slider-animate-button {
    color: {{dark_teal}};
    font-size: 13pt; 
    top: 10px;
  }
  .irs--shiny .irs-handle {
    background: {{yellow}};
    border-color: {{yellow}};
    width: 20px;
    height: 20px;
    top: 19px
  }
  .irs--shiny .irs-handle:hover {
    background: {{light_green}};
    border-color: {{light_green}}
  }
  
  .irs--shiny .irs-handle:active {
    background: {{light_green}};
    border-color: {{light_green}}
  }
  .irs--shiny .irs-bar {
    background: {{teal}};
    border: {{teal}};
  }
  .irs-grid-text {
    font-size: 16px;
    color: {{dark_teal}};
  }
  /* Number above bar showing slider value*/
  .irs--shiny .irs-from,
  .irs--shiny .irs-to,
  .irs--shiny .irs-single {
    font-size: 14px;
    background-color: transparent;
    color: transparent;
    top: -3px
  }
  /* Min and max values above slider bar */
  .irs--shiny .irs-min, .irs--shiny .irs-max {
    background: transparent;
    color: transparent;
    font-size: 1pt;
  }
  .shiny-input-container:has(#tf_idf_n_eps) .irs--shiny .irs-handle:hover {
    background: {{dark_teal}};
    border: {{dark_teal}};
  }
  .shiny-input-container:has(#tf_idf_n_eps) .irs--shiny .irs-handle:active {
    background: {{medium_orange}};
    border: {{medium_orange}};
  }
  ",
  .open = "{{",
  .close = "}}"
)

# table -------------------------------------------------------------------

table_css <- glue(
  "
  .gt_table {
    font-family: var(--bs-body-font-family) !important;
  }
  .ReactTable {
    font-family: var(--bs-body-font-family) !important;
  }
  .sticky_gt .rt-th:first-child,
  .sticky_gt .rt-td:first-child {
    position: sticky !important;
    left: 0;
    z-index: 1;
    background: white;
  }
  .sticky_gt .rt-th:first-child {
    z-index: 2;
  }
  ",
  .open  = "{{",
  .close = "}}"
)

# tooltip -----------------------------------------------------------------

tooltip_css <- glue(
  "
  .bs-tooltip-top .tooltip-arrow::before, 
  .bs-tooltip-auto[data-popper-placement^=top] .tooltip-arrow::before {
    border-top-color: {{dark_teal}};
  }
  .bs-tooltip-end .tooltip-arrow::before, 
  .bs-tooltip-auto[data-popper-placement^=right] .tooltip-arrow::before {
    border-right-color: {{dark_teal}};
  }
  .bs-tooltip-bottom .tooltip-arrow::before, 
  .bs-tooltip-auto[data-popper-placement^=bottom] .tooltip-arrow::before {
    border-bottom-color: {{dark_teal}};
  }
  .bs-tooltip-start .tooltip-arrow::before, 
  .bs-tooltip-auto[data-popper-placement^=left] .tooltip-arrow::before {
    border-left-color: {{dark_teal}};
  }
  .tooltip-inner {
    color: var(--bs-tooltip-color,#fff);
    background-color: {{dark_teal}};
  }
  .tooltip code {
  color: {{yellow}};
  }
  "
  ,
  .open  = "{{",
  .close = "}}"
)

# other -------------------------------------------------------------------

other_css <- glue(
  "
  .accordion {
    --bs-accordion-btn-bg: {{teal2}};
    --bs-accordion-active-bg: {{light_green}};
    --bs-accordion-active-color: {{dark_teal}};
    --bs-accordion-btn-color: {{dark_teal}};
  }
  .legend-toggle-off .legendtoggle {
    cursor: default !important;
  }
  ",
  .open  = "{{",
  .close = "}}"
)

# CSS ---------------------------------------------------------------------

css <- str_c(
  card_css,
  nav_card_css,
  value_box_css,
  button_css,
  slider_css,
  table_css,
  tooltip_css,
  other_css,
  sep = "\n"
)
