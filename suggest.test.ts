import { expect, test } from "bun:test";
import { postSuggestion, resetSuggestLimit, suggestionPayload, webhookUrl } from "./suggest.ts";

test("an empty webhook says submissions are not set up", async () => {
  resetSuggestLimit();
  const outcome = await postSuggestion(
    { name: "Hello", website: "", category: "", stage: "", notes: "A note", by: "Ada" },
    "",
  );
  expect(outcome.ok).toBe(false);
  expect(outcome.error).toBe("Submissions aren't set up yet");
});

test("the committed webhook is empty", () => {
  expect(webhookUrl("")).toBe("");
});

test("the payload does not include a webhook", () => {
  const payload = suggestionPayload({
    name: "Hello",
    website: "",
    category: "",
    stage: "",
    notes: "A note",
    by: "Ada",
  });
  expect(JSON.stringify(payload)).not.toContain("hooks.slack.com");
});
