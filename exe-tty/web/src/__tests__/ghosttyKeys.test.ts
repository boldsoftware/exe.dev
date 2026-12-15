// The pinned ghostty-web's real key handling and WASM key encoder, which the
// terminal views type through.
import { beforeAll, describe, expect, it } from "vitest";
import { resolve } from "node:path";
import { Ghostty, InputHandler } from "ghostty-web";

let ghostty: Ghostty;

beforeAll(async () => {
  ghostty = await Ghostty.load(resolve(import.meta.dirname, "../../ghostty-web/ghostty-vt.wasm"));
});

// press dispatches one keydown and reports what the terminal sent to the
// program, whether it copied its selection, and whether it canceled the
// browser's default action.
function press(code: string, key: string, mods: KeyboardEventInit = {}) {
  const host = document.createElement("div");
  const sent: string[] = [];
  let copied = false;
  const handler = new InputHandler(
    ghostty,
    host,
    (data) => sent.push(data),
    () => {},
    undefined,
    undefined,
    undefined,
    () => (copied = true),
  );
  const event = new KeyboardEvent("keydown", { code, key, cancelable: true, ...mods });
  host.dispatchEvent(event);
  handler.dispose();
  return { sent, copied, canceled: event.defaultPrevented };
}

describe("ghostty-web keys", () => {
  it.each([
    ["Cmd+L", "KeyL", "l"],
    ["Cmd+R", "KeyR", "r"],
    ["Cmd+Left", "ArrowLeft", "ArrowLeft"],
    ["Cmd+V", "KeyV", "v"],
  ])("leaves %s to the browser", (_, code, key) => {
    expect(press(code, key, { metaKey: true })).toEqual({
      sent: [],
      copied: false,
      canceled: false,
    });
  });

  it("copies the selection on Cmd+C", () => {
    expect(press("KeyC", "c", { metaKey: true })).toEqual({
      sent: [],
      copied: true,
      canceled: true,
    });
  });

  it.each([
    ["r", "KeyR", "r", {}, "r"],
    ["Ctrl+R", "KeyR", "r", { ctrlKey: true }, "\x12"],
  ])("sends %s to the program", (_, code, key, mods, data) => {
    expect(press(code, key, mods)).toEqual({ sent: [data], copied: false, canceled: true });
  });
});
