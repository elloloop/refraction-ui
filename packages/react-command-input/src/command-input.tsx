import React, { useRef, useEffect, useImperativeHandle, useState, HTMLAttributes, forwardRef } from 'react';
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
  triggers?: Trigger[];
  renderPopover?: (props: {
    isOpen: boolean;
    trigger: string;
    search: string;
    close: () => void;
    /** Puts `text` in place of the trigger and the word after it, with the caret behind it, and closes. */
    replace: (text: string) => void;
    /** Just below the caret, from the top left of the wrapper. */
    position: { top: number; left: number };
  }) => React.ReactNode;
}

const NO_TRIGGERS: Trigger[] = [];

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

/** Just below the caret, relative to the wrapper; the field's bottom left where it cannot be measured. */
function caretPosition(field: HTMLElement): { top: number; left: number } {
  const wrapper = field.parentElement ?? field;
  const origin = wrapper.getBoundingClientRect();
  const range = rangeToCaret(field);
  range?.collapse(false);
  const caret = range?.getClientRects?.()[0];
  const box = caret ?? field.getBoundingClientRect();
  return { top: box.bottom - origin.top, left: box.left - origin.left };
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
      triggers = NO_TRIGGERS,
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
    }>({
      isOpen: false,
      trigger: '',
      search: '',
      position: { top: 0, left: 0 }
    });
    const hide = () => setPopoverState((prev) => (prev.isOpen ? { ...prev, isOpen: false } : prev));

    // One core for the life of the field, always with the latest triggers and `onChange`.
    const coreRef = useRef<CommandInputCore | null>(null);
    const options: CommandInputOptions = {
      triggers,
      onCommandTriggered: (trigger, search) => {
        setPopoverState({
          isOpen: true,
          trigger: trigger.char,
          search,
          position: fieldRef.current ? caretPosition(fieldRef.current) : { top: 0, left: 0 },
        });
      },
      onStateChange: (state) => {
        // Typed past the word, chosen or given up: nothing is being looked up any more.
        if (!state.activeTrigger) hide();
      },
    };
    useEffect(() => {
      if (coreRef.current) coreRef.current.setOptions(options);
      else coreRef.current = new CommandInputCore(options);
    });

    const close = () => {
      // The core forgets the word too, or the next Enter would still go to it.
      coreRef.current?.handleKeyDown('Escape');
      hide();
    };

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
    useEffect(() => {
      const page = fieldRef.current?.ownerDocument;
      if (!popoverState.isOpen || !page) return;
      const onElsewhere = (event: Event) => {
        if (insideEvent.current !== event) close();
      };
      page.addEventListener('pointerdown', onElsewhere);
      page.addEventListener('focusin', onElsewhere);
      return () => {
        page.removeEventListener('pointerdown', onElsewhere);
        page.removeEventListener('focusin', onElsewhere);
      };
    }, [popoverState.isOpen]);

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
        onPointerDownCapture={noteInside}
        onFocusCapture={noteInside}
      >
        <div
          ref={fieldRef}
          // Enter makes a line break in the text, where `true` makes an element that the text does not tell of.
          contentEditable="plaintext-only"
          suppressContentEditableWarning
          role="textbox"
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
            if (!e.defaultPrevented) coreRef.current?.handleKeyDown(e.key, e);
          }}
          {...props}
        />
        {renderPopover && renderPopover({ ...popoverState, close, replace })}
      </div>
    );
  }
);
