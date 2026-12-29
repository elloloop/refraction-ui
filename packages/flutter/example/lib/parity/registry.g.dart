// Written by scripts/parity/registry.mjs. Do not edit.
import 'package:flutter/widgets.dart';

import 'accordion.dart' as accordion_;
import 'action_list.dart' as action_list_;
import 'adaptive_tab_nav.dart' as adaptive_tab_nav_;
import 'alert.dart' as alert_;
import 'animated_text.dart' as animated_text_;
import 'app_shell.dart' as app_shell_;
import 'audience_feature_card.dart' as audience_feature_card_;
import 'audio_room.dart' as audio_room_;
import 'auth_shell.dart' as auth_shell_;
import 'avatar.dart' as avatar_;
import 'avatar_group.dart' as avatar_group_;
import 'badge.dart' as badge_;
import 'bottom_nav.dart' as bottom_nav_;
import 'brand_network_cell.dart' as brand_network_cell_;
import 'breadcrumbs.dart' as breadcrumbs_;
import 'browser_chrome_mock.dart' as browser_chrome_mock_;
import 'button.dart' as button_;
import 'calendar.dart' as calendar_;
import 'call_controls.dart' as call_controls_;
import 'callout.dart' as callout_;
import 'card.dart' as card_;
import 'card_grid.dart' as card_grid_;
import 'carousel.dart' as carousel_;
import 'charts.dart' as charts_;
import 'chat.dart' as chat_;
import 'chat_bubble.dart' as chat_bubble_;
import 'chat_input.dart' as chat_input_;
import 'checkbox.dart' as checkbox_;
import 'checklist.dart' as checklist_;
import 'code_block.dart' as code_block_;
import 'code_editor.dart' as code_editor_;
import 'collapsible.dart' as collapsible_;
import 'collapsible_rail.dart' as collapsible_rail_;
import 'color_chip.dart' as color_chip_;
import 'combobox.dart' as combobox_;
import 'command.dart' as command_;
import 'command_dialog.dart' as command_dialog_;
import 'command_input.dart' as command_input_;
import 'command_menu.dart' as command_menu_;
import 'composer.dart' as composer_;
import 'content_protection.dart' as content_protection_;
import 'context_menu.dart' as context_menu_;
import 'conversation.dart' as conversation_;
import 'cookie_consent.dart' as cookie_consent_;
import 'data_table.dart' as data_table_;
import 'date_picker.dart' as date_picker_;
import 'device_frame.dart' as device_frame_;
import 'dialog.dart' as dialog_;
import 'diff_viewer.dart' as diff_viewer_;
import 'dropdown_menu.dart' as dropdown_menu_;
import 'editor_status_bar.dart' as editor_status_bar_;
import 'editor_tabs.dart' as editor_tabs_;
import 'emoji_glyph.dart' as emoji_glyph_;
import 'emoji_picker.dart' as emoji_picker_;
import 'emoji_text.dart' as emoji_text_;
import 'empty_state.dart' as empty_state_;
import 'event_calendar.dart' as event_calendar_;
import 'feedback_dialog.dart' as feedback_dialog_;
import 'field.dart' as field_;
import 'file_card.dart' as file_card_;
import 'file_tree.dart' as file_tree_;
import 'file_upload.dart' as file_upload_;
import 'floating_panel.dart' as floating_panel_;
import 'floating_reactions.dart' as floating_reactions_;
import 'flow_editor.dart' as flow_editor_;
import 'footer.dart' as footer_;
import 'form.dart' as form_;
import 'funnel_chart.dart' as funnel_chart_;
import 'gif_picker.dart' as gif_picker_;
import 'graph_view.dart' as graph_view_;
import 'hierarchy_canvas.dart' as hierarchy_canvas_;
import 'highlight_text.dart' as highlight_text_;
import 'icon_button.dart' as icon_button_;
import 'image_viewer.dart' as image_viewer_;
import 'incoming_call_card.dart' as incoming_call_card_;
import 'infinite_canvas.dart' as infinite_canvas_;
import 'inline_editor.dart' as inline_editor_;
import 'input.dart' as input_;
import 'input_group.dart' as input_group_;
import 'install_prompt.dart' as install_prompt_;
import 'instruction_list.dart' as instruction_list_;
import 'jump_to_latest.dart' as jump_to_latest_;
import 'kanban_board.dart' as kanban_board_;
import 'keyboard_shortcut.dart' as keyboard_shortcut_;
import 'keycap.dart' as keycap_;
import 'language_selector.dart' as language_selector_;
import 'level_bars.dart' as level_bars_;
import 'line_chart.dart' as line_chart_;
import 'link_card.dart' as link_card_;
import 'link_preview.dart' as link_preview_;
import 'list_item.dart' as list_item_;
import 'live_captions.dart' as live_captions_;
import 'live_cursors.dart' as live_cursors_;
import 'live_dot.dart' as live_dot_;
import 'live_transcript.dart' as live_transcript_;
import 'location_selector.dart' as location_selector_;
import 'log_viewer.dart' as log_viewer_;
import 'markdown_renderer.dart' as markdown_renderer_;
import 'markup_text.dart' as markup_text_;
import 'marquee_strip.dart' as marquee_strip_;
import 'mascot.dart' as mascot_;
import 'mastery_bar.dart' as mastery_bar_;
import 'media_frame.dart' as media_frame_;
import 'message_row.dart' as message_row_;
import 'mini_map.dart' as mini_map_;
import 'mobile_nav.dart' as mobile_nav_;
import 'mobile_nav_menu.dart' as mobile_nav_menu_;
import 'multi_combobox.dart' as multi_combobox_;
import 'native_select.dart' as native_select_;
import 'nav_item.dart' as nav_item_;
import 'navbar.dart' as navbar_;
import 'numbered_steps.dart' as numbered_steps_;
import 'otp_input.dart' as otp_input_;
import 'page_header.dart' as page_header_;
import 'page_shell.dart' as page_shell_;
import 'pagination.dart' as pagination_;
import 'pane_header.dart' as pane_header_;
import 'password_input.dart' as password_input_;
import 'payment.dart' as payment_;
import 'pinned_bar.dart' as pinned_bar_;
import 'popover.dart' as popover_;
import 'pre_call_lobby.dart' as pre_call_lobby_;
import 'presence_indicator.dart' as presence_indicator_;
import 'pricing_card.dart' as pricing_card_;
import 'progress_display.dart' as progress_display_;
import 'question_flow.dart' as question_flow_;
import 'radial_gauge.dart' as radial_gauge_;
import 'radio.dart' as radio_;
import 'radio_group.dart' as radio_group_;
import 'rating_scale.dart' as rating_scale_;
import 'reaction_bar.dart' as reaction_bar_;
import 'reaction_tray.dart' as reaction_tray_;
import 'resizable_layout.dart' as resizable_layout_;
import 'rich_editor.dart' as rich_editor_;
import 'search_bar.dart' as search_bar_;
import 'section_head.dart' as section_head_;
import 'segmented_control.dart' as segmented_control_;
import 'select.dart' as select_;
import 'separator.dart' as separator_;
import 'series_line_chart.dart' as series_line_chart_;
import 'sheet.dart' as sheet_;
import 'shortcuts_dialog.dart' as shortcuts_dialog_;
import 'sidebar.dart' as sidebar_;
import 'skeleton.dart' as skeleton_;
import 'skip_to_content.dart' as skip_to_content_;
import 'slide_viewer.dart' as slide_viewer_;
import 'slider.dart' as slider_;
import 'slot_picker.dart' as slot_picker_;
import 'snackbar.dart' as snackbar_;
import 'social_auth_button.dart' as social_auth_button_;
import 'sortable_list.dart' as sortable_list_;
import 'spinner.dart' as spinner_;
import 'split_button.dart' as split_button_;
import 'stat_grid.dart' as stat_grid_;
import 'status_badge.dart' as status_badge_;
import 'status_indicator.dart' as status_indicator_;
import 'step_card.dart' as step_card_;
import 'steps.dart' as steps_;
import 'sticky_note.dart' as sticky_note_;
import 'swatch_picker.dart' as swatch_picker_;
import 'switch.dart' as switch_;
import 'table.dart' as table_;
import 'table_of_contents.dart' as table_of_contents_;
import 'tabs.dart' as tabs_;
import 'task_list.dart' as task_list_;
import 'terminal.dart' as terminal_;
import 'test_results.dart' as test_results_;
import 'textarea.dart' as textarea_;
import 'theme.dart' as theme_;
import 'theme_toggle.dart' as theme_toggle_;
import 'thread_summary.dart' as thread_summary_;
import 'thread_view.dart' as thread_view_;
import 'time_picker.dart' as time_picker_;
import 'timeline.dart' as timeline_;
import 'toast.dart' as toast_;
import 'tooltip.dart' as tooltip_;
import 'version_selector.dart' as version_selector_;
import 'video_grid.dart' as video_grid_;
import 'video_player.dart' as video_player_;
import 'video_stage.dart' as video_stage_;
import 'video_tile.dart' as video_tile_;
import 'virtual_list.dart' as virtual_list_;
import 'voice_note.dart' as voice_note_;
import 'voice_pill.dart' as voice_pill_;
import 'waveform.dart' as waveform_;
import 'wizard.dart' as wizard_;

final Map<String, Map<String, WidgetBuilder>> parityExamples = {
  'accordion': accordion_.examples,
  'action-list': action_list_.examples,
  'adaptive-tab-nav': adaptive_tab_nav_.examples,
  'alert': alert_.examples,
  'animated-text': animated_text_.examples,
  'app-shell': app_shell_.examples,
  'audience-feature-card': audience_feature_card_.examples,
  'audio-room': audio_room_.examples,
  'auth-shell': auth_shell_.examples,
  'avatar': avatar_.examples,
  'avatar-group': avatar_group_.examples,
  'badge': badge_.examples,
  'bottom-nav': bottom_nav_.examples,
  'brand-network-cell': brand_network_cell_.examples,
  'breadcrumbs': breadcrumbs_.examples,
  'browser-chrome-mock': browser_chrome_mock_.examples,
  'button': button_.examples,
  'calendar': calendar_.examples,
  'call-controls': call_controls_.examples,
  'callout': callout_.examples,
  'card': card_.examples,
  'card-grid': card_grid_.examples,
  'carousel': carousel_.examples,
  'charts': charts_.examples,
  'chat': chat_.examples,
  'chat-bubble': chat_bubble_.examples,
  'chat-input': chat_input_.examples,
  'checkbox': checkbox_.examples,
  'checklist': checklist_.examples,
  'code-block': code_block_.examples,
  'code-editor': code_editor_.examples,
  'collapsible': collapsible_.examples,
  'collapsible-rail': collapsible_rail_.examples,
  'color-chip': color_chip_.examples,
  'combobox': combobox_.examples,
  'command': command_.examples,
  'command-dialog': command_dialog_.examples,
  'command-input': command_input_.examples,
  'command-menu': command_menu_.examples,
  'composer': composer_.examples,
  'content-protection': content_protection_.examples,
  'context-menu': context_menu_.examples,
  'conversation': conversation_.examples,
  'cookie-consent': cookie_consent_.examples,
  'data-table': data_table_.examples,
  'date-picker': date_picker_.examples,
  'device-frame': device_frame_.examples,
  'dialog': dialog_.examples,
  'diff-viewer': diff_viewer_.examples,
  'dropdown-menu': dropdown_menu_.examples,
  'editor-status-bar': editor_status_bar_.examples,
  'editor-tabs': editor_tabs_.examples,
  'emoji-glyph': emoji_glyph_.examples,
  'emoji-picker': emoji_picker_.examples,
  'emoji-text': emoji_text_.examples,
  'empty-state': empty_state_.examples,
  'event-calendar': event_calendar_.examples,
  'feedback-dialog': feedback_dialog_.examples,
  'field': field_.examples,
  'file-card': file_card_.examples,
  'file-tree': file_tree_.examples,
  'file-upload': file_upload_.examples,
  'floating-panel': floating_panel_.examples,
  'floating-reactions': floating_reactions_.examples,
  'flow-editor': flow_editor_.examples,
  'footer': footer_.examples,
  'form': form_.examples,
  'funnel-chart': funnel_chart_.examples,
  'gif-picker': gif_picker_.examples,
  'graph-view': graph_view_.examples,
  'hierarchy-canvas': hierarchy_canvas_.examples,
  'highlight-text': highlight_text_.examples,
  'icon-button': icon_button_.examples,
  'image-viewer': image_viewer_.examples,
  'incoming-call-card': incoming_call_card_.examples,
  'infinite-canvas': infinite_canvas_.examples,
  'inline-editor': inline_editor_.examples,
  'input': input_.examples,
  'input-group': input_group_.examples,
  'install-prompt': install_prompt_.examples,
  'instruction-list': instruction_list_.examples,
  'jump-to-latest': jump_to_latest_.examples,
  'kanban-board': kanban_board_.examples,
  'keyboard-shortcut': keyboard_shortcut_.examples,
  'keycap': keycap_.examples,
  'language-selector': language_selector_.examples,
  'level-bars': level_bars_.examples,
  'line-chart': line_chart_.examples,
  'link-card': link_card_.examples,
  'link-preview': link_preview_.examples,
  'list-item': list_item_.examples,
  'live-captions': live_captions_.examples,
  'live-cursors': live_cursors_.examples,
  'live-dot': live_dot_.examples,
  'live-transcript': live_transcript_.examples,
  'location-selector': location_selector_.examples,
  'log-viewer': log_viewer_.examples,
  'markdown-renderer': markdown_renderer_.examples,
  'markup-text': markup_text_.examples,
  'marquee-strip': marquee_strip_.examples,
  'mascot': mascot_.examples,
  'mastery-bar': mastery_bar_.examples,
  'media-frame': media_frame_.examples,
  'message-row': message_row_.examples,
  'mini-map': mini_map_.examples,
  'mobile-nav': mobile_nav_.examples,
  'mobile-nav-menu': mobile_nav_menu_.examples,
  'multi-combobox': multi_combobox_.examples,
  'native-select': native_select_.examples,
  'nav-item': nav_item_.examples,
  'navbar': navbar_.examples,
  'numbered-steps': numbered_steps_.examples,
  'otp-input': otp_input_.examples,
  'page-header': page_header_.examples,
  'page-shell': page_shell_.examples,
  'pagination': pagination_.examples,
  'pane-header': pane_header_.examples,
  'password-input': password_input_.examples,
  'payment': payment_.examples,
  'pinned-bar': pinned_bar_.examples,
  'popover': popover_.examples,
  'pre-call-lobby': pre_call_lobby_.examples,
  'presence-indicator': presence_indicator_.examples,
  'pricing-card': pricing_card_.examples,
  'progress-display': progress_display_.examples,
  'question-flow': question_flow_.examples,
  'radial-gauge': radial_gauge_.examples,
  'radio': radio_.examples,
  'radio-group': radio_group_.examples,
  'rating-scale': rating_scale_.examples,
  'reaction-bar': reaction_bar_.examples,
  'reaction-tray': reaction_tray_.examples,
  'resizable-layout': resizable_layout_.examples,
  'rich-editor': rich_editor_.examples,
  'search-bar': search_bar_.examples,
  'section-head': section_head_.examples,
  'segmented-control': segmented_control_.examples,
  'select': select_.examples,
  'separator': separator_.examples,
  'series-line-chart': series_line_chart_.examples,
  'sheet': sheet_.examples,
  'shortcuts-dialog': shortcuts_dialog_.examples,
  'sidebar': sidebar_.examples,
  'skeleton': skeleton_.examples,
  'skip-to-content': skip_to_content_.examples,
  'slide-viewer': slide_viewer_.examples,
  'slider': slider_.examples,
  'slot-picker': slot_picker_.examples,
  'snackbar': snackbar_.examples,
  'social-auth-button': social_auth_button_.examples,
  'sortable-list': sortable_list_.examples,
  'spinner': spinner_.examples,
  'split-button': split_button_.examples,
  'stat-grid': stat_grid_.examples,
  'status-badge': status_badge_.examples,
  'status-indicator': status_indicator_.examples,
  'step-card': step_card_.examples,
  'steps': steps_.examples,
  'sticky-note': sticky_note_.examples,
  'swatch-picker': swatch_picker_.examples,
  'switch': switch_.examples,
  'table': table_.examples,
  'table-of-contents': table_of_contents_.examples,
  'tabs': tabs_.examples,
  'task-list': task_list_.examples,
  'terminal': terminal_.examples,
  'test-results': test_results_.examples,
  'textarea': textarea_.examples,
  'theme': theme_.examples,
  'theme-toggle': theme_toggle_.examples,
  'thread-summary': thread_summary_.examples,
  'thread-view': thread_view_.examples,
  'time-picker': time_picker_.examples,
  'timeline': timeline_.examples,
  'toast': toast_.examples,
  'tooltip': tooltip_.examples,
  'version-selector': version_selector_.examples,
  'video-grid': video_grid_.examples,
  'video-player': video_player_.examples,
  'video-stage': video_stage_.examples,
  'video-tile': video_tile_.examples,
  'virtual-list': virtual_list_.examples,
  'voice-note': voice_note_.examples,
  'voice-pill': voice_pill_.examples,
  'waveform': waveform_.examples,
  'wizard': wizard_.examples,
};
