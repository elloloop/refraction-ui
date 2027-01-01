/// Refraction UI for Flutter — a headless, accessible, token-driven UI
/// component library.
///
/// Refraction UI ships the same primitive set across React, Astro,
/// and Flutter so a single design language travels with your product across
/// every surface. Components are built on a small set of semantic color
/// tokens (see [RefractionColors]) and a single [RefractionThemeData] so an
/// app-wide visual change is one line. See [RefractionThemeExtension] for
/// the convenience [BuildContext] getters used throughout the docs.
/// Live demo of the Flutter primitives:
/// <https://elloloop.github.io/refraction-ui/flutter/>
/// ## Getting started
/// Wrap your app in a [RefractionTheme] near the root and pass a
/// [RefractionThemeData] — every Refraction widget below it picks up the
/// active palette via the [RefractionThemeExtension] getters on
/// [BuildContext].
/// ```dart
/// import 'package:flutter/material.dart';
/// import 'package:refraction_ui/refraction_ui.dart';
/// void main() {
///   runApp(
///     RefractionTheme(
///       data: RefractionThemeData.light(),
///       child: const MaterialApp(home: MyHomePage()),
///     ),
///   );
/// }
/// ```
/// Switch palettes by swapping the factory — for example
/// `RefractionThemeData.fintechDark()` or `RefractionThemeData.wellnessLight()`.
///
/// For light and dark together put a [RefractionThemeProvider] in its place. It
/// follows the device, and a [RefractionThemeToggle] lets a person choose.
library;

export 'src/theme/refraction_category_colors.dart';
export 'src/theme/refraction_colors.dart';
export 'src/theme/refraction_component_style.dart';
export 'src/theme/refraction_syntax_colors.dart';
export 'src/theme/refraction_theme.dart';
export 'src/theme/refraction_theme_data.dart';
export 'src/theme/refraction_theme_provider.dart';
export 'src/theme/refraction_typography.dart';
// The package's own line icons, which its components draw by default.
export 'src/internal/line_icons.dart'
    show RefractionIcon, RefractionIconShape, RefractionIcons;
export 'src/data/third_party_licenses.dart';
export 'src/components/accordion.dart';
export 'src/components/theme_toggle.dart';
export 'src/components/command_dialog.dart';
export 'src/components/diff_viewer.dart';
export 'src/components/dropdown_menu.dart';
export 'src/components/command_menu.dart';
export 'src/components/event_calendar.dart';
export 'src/components/floating_panel.dart';
export 'src/components/image_viewer.dart';
export 'src/components/radio_group.dart';
export 'src/components/avatar.dart';
export 'src/components/badge.dart';
export 'src/components/button.dart';
export 'src/components/checkbox.dart';
export 'src/components/chat_input.dart';
export 'src/components/chat_bubble.dart';
export 'src/components/composer.dart';
// Drive-by packaging fix: RefractionMobileNav shipped in 0.42.0 but was
// never exported from the barrel, so consumers (and the example app)
// couldn't reference it.
export 'src/components/mobile_nav.dart';
export 'src/components/mobile_nav_menu.dart';
export 'src/components/dialog.dart';
export 'src/components/incoming_call_card.dart';
export 'src/components/install_prompt.dart';
export 'src/components/input.dart';
export 'src/components/shortcuts_dialog.dart';
export 'src/components/textarea.dart';

export 'src/components/input_group.dart';
export 'src/components/search_bar.dart';
export 'src/components/otp_input.dart';
export 'src/components/placement.dart';
export 'src/components/popover.dart';
export 'src/components/select.dart';
export 'src/components/switch.dart';
export 'src/components/data_table.dart';
export 'src/components/table.dart';
export 'src/components/tabs.dart';
export 'src/components/time_picker.dart';
export 'src/components/toast.dart';
export 'src/components/snackbar.dart';
export 'src/components/swatch_picker.dart';
export 'src/components/tooltip.dart';
export 'src/components/file_upload.dart';
export 'src/components/link_preview.dart';
export 'src/components/file_card.dart';
export 'src/components/card.dart';
export 'src/components/card_grid.dart';
export 'src/components/date_picker.dart';
export 'src/components/device_frame.dart';
export 'src/components/navbar.dart';
export 'src/components/sidebar.dart';
export 'src/components/bottom_nav.dart';
export 'src/components/breadcrumbs.dart';
export 'src/components/footer.dart';
export 'src/components/skeleton.dart';
export 'src/components/spinner.dart';
export 'src/components/carousel.dart';
export 'src/components/collapsible.dart';
export 'src/telemetry/telemetry.dart';
// Analytics — headless Segment-spec collector/router (1:1 port of
// @refraction-ui/analytics). Uniform API/structure across web/Android/iOS/
// desktop; platform differences are internal behind conditional imports.
//
// `createConsoleSink` is hidden here because it collides with the telemetry
// module's flat-barrel `createConsoleSink` (telemetry owns the flat barrel,
// unchanged). The full analytics surface — including its `createConsoleSink`
// — is available with no parity loss via the namespaced entrypoint
// `package:refraction_ui/analytics.dart`.
export 'src/analytics/analytics.dart' hide createConsoleSink;
export 'src/ai/ai.dart';
export 'src/components/emoji_picker.dart';
export 'src/components/code_editor.dart';
export 'src/components/command_input.dart';
export 'src/components/inline_editor.dart';
export 'src/components/rich_editor.dart';
export 'src/components/language_selector.dart';
export 'src/components/location_selector.dart';
export 'src/components/file_tree.dart';
export 'src/components/pagination.dart';
export 'src/components/steps.dart';
export 'src/components/resizable_layout.dart';
export 'src/components/resizable_pane_options.dart';
export 'src/components/app_shell.dart';
export 'src/components/auth_shell.dart';
export 'src/components/page_shell.dart';
export 'src/components/table_of_contents.dart';
export 'src/components/markdown_renderer.dart';
export 'src/components/animated_text.dart';
export 'src/components/slide_viewer.dart';
export 'src/components/charts.dart';
export 'src/components/funnel_chart.dart';
export 'src/components/series_line_chart.dart';
export 'src/components/waveform.dart';
export 'src/components/voice_pill.dart';
export 'src/components/voice_note.dart';
export 'src/components/reaction_bar.dart';
export 'src/components/sheet.dart';
export 'src/components/cookie_consent.dart';
export 'src/components/content_protection.dart';
export 'src/components/field.dart';
export 'src/components/context_menu.dart';
export 'src/components/form.dart';
export 'src/components/payment.dart';
export 'src/components/calendar.dart';
export 'src/components/thread_view.dart';
export 'src/components/conversation.dart';
export 'src/components/chat.dart';
export 'src/components/presence_indicator.dart';
export 'src/components/status_indicator.dart';
export 'src/components/status_badge.dart';
export 'src/components/live_dot.dart';
export 'src/components/level_bars.dart';
export 'src/components/keyboard_shortcut.dart';
export 'src/components/shortcut_listener.dart';
export 'src/components/icon_button.dart';
export 'src/components/keycap.dart';
export 'src/components/list_item.dart';
export 'src/components/nav_item.dart';
export 'src/components/highlight_text.dart';
export 'src/components/markup_text.dart';
export 'src/components/instruction_list.dart';
export 'src/components/step_card.dart';
export 'src/components/color_chip.dart';
export 'src/components/message_row.dart';
export 'src/components/thread_summary.dart';
export 'src/components/jump_to_latest.dart';
export 'src/components/pinned_bar.dart';
export 'src/components/reaction_tray.dart';
export 'src/components/gif_picker.dart';
export 'src/components/adaptive_tab_nav.dart';
export 'src/components/collapsible_rail.dart';
export 'src/components/log_viewer.dart';
export 'src/components/version_selector.dart';
export 'src/components/virtual_list.dart';
export 'src/components/skip_to_content.dart';
export 'src/components/feedback_dialog.dart';
export 'src/components/alert.dart';
export 'src/components/callout.dart';

export 'src/components/command.dart';
export 'src/components/code_block.dart';
export 'src/components/avatar_group.dart';
export 'src/components/combobox.dart';
export 'src/components/multi_combobox.dart';
export 'src/components/link_card.dart';
export 'src/components/progress_display.dart';
export 'src/components/question_flow.dart';
export 'src/components/question_flow_definition.dart';
export 'src/components/radio.dart';
export 'src/components/slider.dart';
export 'src/components/segmented_control.dart';
export 'src/components/password_input.dart';
export 'src/components/social_auth_button.dart';
export 'src/components/separator.dart';
export 'src/components/empty_state.dart';

// Marketing & Landing components
export 'src/components/section_head.dart';
export 'src/components/page_header.dart';
export 'src/components/pane_header.dart';
export 'src/components/action_list.dart';
export 'src/components/media_frame.dart';
export 'src/components/stat_grid.dart';
export 'src/components/numbered_steps.dart';
export 'src/components/pricing_card.dart';
export 'src/components/brand_network_cell.dart';
export 'src/components/marquee_strip.dart';
export 'src/components/browser_chrome_mock.dart';
export 'src/components/mastery_bar.dart';
export 'src/components/audience_feature_card.dart';

// Pipeline & IDE Chrome components
export 'src/components/sortable_list.dart';
export 'src/components/split_button.dart';
export 'src/components/kanban_board.dart';
export 'src/components/slot_picker.dart';
export 'src/components/editor_tabs.dart';
export 'src/components/editor_status_bar.dart';
export 'src/components/terminal.dart';
export 'src/components/test_results.dart';

// Video Conferencing & Media components.
// The video player/tile/grid components moved to the sibling package
// `refraction_ui_media` so the core no longer bundles the native
// `video_player` plugin.
export 'src/components/call_controls.dart';
export 'src/components/live_captions.dart';
export 'src/components/live_transcript.dart';
export 'src/components/audio_room.dart';
export 'src/components/floating_reactions.dart';
export 'src/components/pre_call_lobby.dart';

// Canvas & Diagramming components
export 'src/components/infinite_canvas.dart';
export 'src/components/sticky_note.dart';
export 'src/components/flow_editor.dart';
export 'src/components/graph_view.dart';
export 'src/components/hierarchy_canvas.dart';
export 'src/components/live_cursors.dart';
export 'src/components/mini_map.dart';

// Forms, Assessment & Misc components
export 'src/components/rating_scale.dart';
export 'src/components/wizard.dart';
export 'src/components/radial_gauge.dart';
export 'src/components/timeline.dart';
export 'src/components/mascot.dart';
export 'src/components/checklist.dart';
export 'src/components/task_dates.dart';
export 'src/components/task_list.dart';

export 'src/data/unicode_emoji.dart';
export 'src/components/emoji_glyph.dart';
export 'src/components/emoji_text.dart';
export 'src/auth/auth.dart';
