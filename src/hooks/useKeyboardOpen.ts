import { useEffect, useState } from "react";

/** Fields that open the on-screen keyboard. */
const isTypingField = (el: EventTarget | null): boolean => {
  if (!(el instanceof HTMLElement)) return false;
  if (el.isContentEditable || el instanceof HTMLTextAreaElement || el instanceof HTMLSelectElement) return true;
  if (!(el instanceof HTMLInputElement)) return false;
  return !["checkbox", "radio", "button", "submit", "reset", "range", "color", "file", "image"].includes(el.type);
};

/**
 * True while a text field has focus (the phone keyboard is up).
 *
 * iOS, mostly in the home-screen app, sometimes leaves position:fixed
 * elements where they were while the keyboard was open, so the bottom tab bar
 * ends up floating in the middle of the screen. When the keyboard closes we
 * scroll 1px and back, which makes iOS lay fixed elements out again.
 */
export function useKeyboardOpen(): boolean {
  const [open, setOpen] = useState(false);

  useEffect(() => {
    const timers: number[] = [];
    const relayout = () => {
      const y = window.scrollY;
      window.scrollTo(window.scrollX, y + 1);
      window.scrollTo(window.scrollX, y);
    };
    const onFocusIn = (e: FocusEvent) => {
      if (isTypingField(e.target)) setOpen(true);
    };
    const onFocusOut = (e: FocusEvent) => {
      // Moving straight to another field keeps the keyboard up.
      if (isTypingField(e.relatedTarget)) return;
      setOpen(false);
      // The keyboard animates out over ~250ms; nudge after it is gone too.
      timers.push(window.setTimeout(relayout, 50), window.setTimeout(relayout, 400));
    };
    const vv = window.visualViewport;
    let lastHeight = vv?.height ?? 0;
    const onViewportResize = () => {
      if (!vv) return;
      if (vv.height > lastHeight + 100) relayout(); // keyboard just closed
      lastHeight = vv.height;
    };

    document.addEventListener("focusin", onFocusIn);
    document.addEventListener("focusout", onFocusOut);
    vv?.addEventListener("resize", onViewportResize);
    return () => {
      document.removeEventListener("focusin", onFocusIn);
      document.removeEventListener("focusout", onFocusOut);
      vv?.removeEventListener("resize", onViewportResize);
      timers.forEach((t) => window.clearTimeout(t));
    };
  }, []);

  return open;
}
