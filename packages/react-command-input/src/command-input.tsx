import React, { useRef, useEffect, useLayoutEffect, useImperativeHandle, useState, HTMLAttributes, forwardRef } from 'react';
import {
  CommandInput as CommandInputCore,
  commandInputFieldClass,
  commandInputWrapperClass,
  type CommandInputOptions,
  type Trigger,
} from '@refraction-ui/command-input';
import { cn } from '@refraction-ui/shared';

export interface CommandInputProps extends Omit<HTMLAttributes<HTMLDivElement>, 'onChange'> {
  value?: string;
  onChange?: (value: string) => void;
  /** Shown while the field is empty. */
  placeholder?: string;
  /** Dims the field, and takes neither the focus nor text. */
  disabled?: boolean;
  triggers?: Trigger[];
  /**
   * How wide your popover is, in pixels. With it, `position.left` keeps a popover of that width
   * inside the window, and right to left the popover ends at the caret. Where your popover, the
   * element right after the field, has no room below the caret's line, `position.top` puts it above
   * that line, with the same room between.
   */
  popoverWidth?: number;
  /** Enter was pressed while a word that starts with a trigger was being typed. The word stays in the text. */
  onCommandCommit?: (trigger: string, search: string) => void;
  /** Such a word was given up: with Escape, or by a press or the focus going elsewhere. */
  onCommandCancel?: () => void;
  renderPopover?: (props: {
    isOpen: boolean;
    trigger: string;
    search: string;
    close: () => void;
    /** Puts `text` in place of the trigger and the word after it, with the caret behind it, and closes. */
    replace: (text: string) => void;
    /** Just below the caret, from the top left of the wrapper; see `popoverWidth` for above it. */
    position: { top: number; left: number };
  }) => React.ReactNode;
}

const NO_TRIGGERS: Trigger[] = [];

/** The least room between a popover and the edge of the window. */
const WINDOW_MARGIN = 8;

/** The part of the field's text in front of the caret, or `undefined` while the caret is elsewhere. */
function rangeToCaret(field: HTMLElement): Range | undefined {
  const selection = field.ownerDocument.getSelection();
  if (!selection || selection.rangeCount === 0) return undefined;
  const caret = selection.getRangeAt(0);
  if (!field.contains(caret.endContainer)) return undefined;
  const range = field.ownerDocument.createRange();
  range.selectNodeContents(field);
  range.setEnd(caret.endContainer, caret.endOffset);
  return range;
}

function caretOffset(field: HTMLElement): number {
  return rangeToCaret(field)?.toString().length ?? field.textContent?.length ?? 0;
}

/**
 * Below the line of the caret, relative to the wrapper; the field's bottom where it cannot be measured.
 * `left` is the caret's, or for a popover of a known width where that one starts.
 */
function caretPosition(field: HTMLElement, popoverWidth?: number) {
  const wrapper = field.parentElement ?? field;
  const origin = wrapper.getBoundingClientRect();
  const range = rangeToCaret(field);
  range?.collapse(false);
  const caret = range?.getClientRects?.()[0];
  const box = caret ?? field.getBoundingClientRect();
  const style = field.ownerDocument.defaultView!.getComputedStyle(field);
  // The caret's box is that of the letters, which a line leaves room around.
  const leading = caret ? Math.max(0, (parseFloat(style.lineHeight) || 0) - caret.height) / 2 : 0;
  let left = box.left;
  if (popoverWidth !== undefined) {
    const room = field.ownerDocument.documentElement.clientWidth - 2 * WINDOW_MARGIN;
    const width = Math.min(popoverWidth, room);
    const start = style.direction === 'rtl' ? box.right - width : box.left;
    left = Math.min(Math.max(start, WINDOW_MARGIN), WINDOW_MARGIN + room - width);
  }
  return {
    position: { top: box.bottom + leading - origin.top, left: left - origin.left },
    lineTop: box.top - leading - origin.top,
  };
}

function moveCaretToEnd(field: HTMLElement) {
  const selection = field.ownerDocument.getSelection();
  selection?.selectAllChildren(field);
  selection?.collapseToEnd();
}

/**
 * The text of the field. A browser needs a line break of its own after the last one, or the caret has
 * no line to stand on. That one is not the person's.
 */
function readText(field: HTMLElement) {
  return (field.textContent ?? '').replace(/\n$/, '');
}

function writeText(field: HTMLElement, text: string) {
  field.textContent = text.endsWith('\n') ? `${text}\n` : text;
}

/** Makes `text` the whole of the field's text, with the caret after `caret` characters. */
function setText(field: HTMLElement, text: string, caret: number) {
  writeText(field, text);
  field.focus();
  if (field.firstChild) field.ownerDocument.getSelection()?.collapse(field.firstChild, caret);
}

export const CommandInput = forwardRef<HTMLDivElement, CommandInputProps>(
  function CommandInput(
    {
      value = '',
      onChange,
      placeholder,
      disabled = false,
      triggers = NO_TRIGGERS,
      popoverWidth,
      onCommandCommit,
      onCommandCancel,
      renderPopover,
      className,
      onInput,
      onKeyDown,
      ...props
    },
    ref
  ) {
    const fieldRef = useRef<HTMLDivElement>(null);
    useImperativeHandle(ref, () => fieldRef.current as HTMLDivElement, []);
    const [popoverState, setPopoverState] = useState<{
      isOpen: boolean;
      trigger: string;
      search: string;
      position: { top: number; left: number };
      /** The top of the caret's line, from the top of the wrapper. */
      lineTop: number;
    }>({
      isOpen: false,
      trigger: '',
      search: '',
      position: { top: 0, left: 0 },
      lineTop: 0
    });
    const hide = () => setPopoverState((prev) => (prev.isOpen ? { ...prev, isOpen: false } : prev));

    // One core for the life of the field, always with the latest triggers and callbacks.
    const coreRef = useRef<CommandInputCore | null>(null);
    const options: CommandInputOptions = {
      triggers,
      onCommandTriggered: (trigger, search) => {
        setPopoverState({
          isOpen: true,
          trigger: trigger.char,
          search,
          ...(fieldRef.current
            ? caretPosition(fieldRef.current, popoverWidth)
            : { position: { top: 0, left: 0 }, lineTop: 0 }),
        });
      },
      onCommandCommit: (trigger, search) => onCommandCommit?.(trigger.char, search),
      onCommandCancel,
      onStateChange: (state) => {
        // Typed past the word, chosen or given up: nothing is being looked up any more.
        if (!state.activeTrigger) hide();
      },
    };
    useEffect(() => {
      if (coreRef.current) coreRef.current.setOptions(options);
      else coreRef.current = new CommandInputCore(options);
    });

    // The core forgets the word too, or the next Enter would still go to it.
    const close = () => coreRef.current?.forget();

    const replace = (text: string) => {
      const field = fieldRef.current;
      const state = coreRef.current?.getState();
      if (!field || !state?.activeTrigger) return;
      const { rawText, cursorPosition, activeTrigger, activeCommandText } = state;
      const before = rawText.slice(0, cursorPosition - (activeCommandText ?? '').length - activeTrigger.char.length) + text;
      const next = before + rawText.slice(cursorPosition);
      setText(field, next, before.length);
      close();
      onChange?.(next);
    };

    // A press or the focus going elsewhere closes it. The handlers below see what happens inside,
    // also in a popover that is rendered in another place of the page.
    const insideEvent = useRef<Event | null>(null);
    const noteInside = (event: React.SyntheticEvent) => {
      insideEvent.current = event.nativeEvent;
    };
    // A press inside may take the focus from the field to nothing, which gives nothing up.
    const pressedInside = useRef(false);
    const notePress = (event: React.PointerEvent) => {
      noteInside(event);
      pressedInside.current = true;
      const page = event.currentTarget.ownerDocument;
      // A finger that scrolls ends in `pointercancel`, with no `pointerup`.
      const released = () => {
        pressedInside.current = false;
        page.removeEventListener('pointerup', released);
        page.removeEventListener('pointercancel', released);
      };
      page.addEventListener('pointerup', released);
      page.addEventListener('pointercancel', released);
    };
    // Focus that moves to another element is heard below; this is for focus that goes to none.
    const onBlur = (event: React.FocusEvent) => {
      const field = fieldRef.current;
      if (event.relatedTarget || pressedInside.current || !popoverState.isOpen) return;
      // A window that loses the focus leaves it in the field.
      if (field && field.ownerDocument.activeElement !== field) coreRef.current?.handleKeyDown('Escape');
    };
    useEffect(() => {
      const page = fieldRef.current?.ownerDocument;
      if (!popoverState.isOpen || !page) return;
      const onElsewhere = (event: Event) => {
        // As Escape does: the word is given up.
        if (insideEvent.current !== event) coreRef.current?.handleKeyDown('Escape');
      };
      // The word goes with the caret, which a key or a press may also move.
      const onCaret = () => {
        const field = fieldRef.current;
        const core = coreRef.current;
        const caret = field ? rangeToCaret(field)?.toString().length : undefined;
        if (!field || !core || caret === undefined || caret === core.getState().cursorPosition) return;
        core.handleInput(readText(field), caret);
      };
      page.addEventListener('pointerdown', onElsewhere);
      page.addEventListener('focusin', onElsewhere);
      page.addEventListener('selectionchange', onCaret);
      return () => {
        page.removeEventListener('pointerdown', onElsewhere);
        page.removeEventListener('focusin', onElsewhere);
        page.removeEventListener('selectionchange', onCaret);
      };
    }, [popoverState.isOpen]);

    // Only a drawn popover has a height, so it is turned above the line before anyone sees it below.
    useLayoutEffect(() => {
      const field = fieldRef.current;
      const popover = field?.nextElementSibling;
      const { isOpen, position, lineTop } = popoverState;
      if (!isOpen || popoverWidth === undefined || !field || !popover) return;
      const box = popover.getBoundingClientRect();
      if (box.bottom <= field.ownerDocument.documentElement.clientHeight - WINDOW_MARGIN) return;
      const origin = (field.parentElement ?? field).getBoundingClientRect();
      // What you leave between `position.top` and your popover.
      const gap = box.top - origin.top - position.top;
      if (origin.top + lineTop - gap - box.height < WINDOW_MARGIN) return;
      const top = lineTop - box.height - 2 * gap;
      // Less than a pixel apart is where it already is.
      if (Math.abs(top - position.top) < 1) return;
      setPopoverState((prev) => ({ ...prev, position: { ...position, top } }));
    }, [popoverState, popoverWidth]);

    // Handle external value changes
    useEffect(() => {
      const field = fieldRef.current;
      if (!field || readText(field) === value) return;
      writeText(field, value);
      if (field.ownerDocument.activeElement === field) moveCaretToEnd(field);
    }, [value]);

    return (
      <div
        className={cn(commandInputWrapperClass, className)}
        onPointerDownCapture={notePress}
        onFocusCapture={noteInside}
        onBlur={onBlur}
      >
        <div
          ref={fieldRef}
          // Enter makes a line break in the text, where `true` makes an element that the text does not tell of.
          contentEditable={disabled ? false : 'plaintext-only'}
          suppressContentEditableWarning
          role="textbox"
          aria-multiline="true"
          aria-disabled={disabled || undefined}
          // The attribute is what the empty field shows, and the other one what a screen reader reads.
          {...{ placeholder }}
          aria-placeholder={placeholder}
          className={commandInputFieldClass}
          onInput={(e) => {
            onInput?.(e);
            const field = e.currentTarget;
            const text = readText(field);
            // A browser leaves a line break behind when the last letter goes; the placeholder needs it gone.
            if (!text && field.firstChild) field.textContent = '';
            coreRef.current?.handleInput(text, caretOffset(field));
            onChange?.(text);
          }}
          onKeyDown={(e) => {
            onKeyDown?.(e);
            // While an input method is composing, the keys are its own.
            if (!e.defaultPrevented && !e.nativeEvent.isComposing) coreRef.current?.handleKeyDown(e.key, e);
          }}
          {...props}
        />
        {renderPopover?.({
          isOpen: popoverState.isOpen && !disabled,
          trigger: popoverState.trigger,
          search: popoverState.search,
          position: popoverState.position,
          close,
          replace,
        })}
      </div>
    );
  }
);
