import { contextBlock, languageInstruction, PromptContext } from './shared';

const MARKDOWN_RULES = `Formatting rules:
- Write GitHub-flavoured Markdown: "## " headings, short paragraphs, "- " bullet lists, **bold** for key terms, numbered lists for steps.
- Write mathematics in LaTeX: inline as $...$ and display equations on their own line as $$...$$. Never put LaTeX inside code blocks.
- Do not wrap the whole answer in a code block. No HTML.`;

export function buildExplainInstruction(ctx: PromptContext): string {
  return `${contextBlock(ctx)}

Explain this material to a student as a patient, friendly teacher would.
- Start with one line "# <short title>".
- If the student asked about something specific, focus on that; otherwise explain the material's main ideas in order.
- Use simple words first, then the correct technical terms. Give at least one concrete example or analogy for each hard idea.
- End with a "## " section of 3–5 key points to remember.
- ${languageInstruction(ctx.language, 'of the explanation')}

${MARKDOWN_RULES}`;
}

export function buildSolveInstruction(ctx: PromptContext): string {
  return `${contextBlock(ctx)}

Solve the problem(s) or question(s) in the material (or the one the student wrote) step by step, as an excellent teacher would on the board.
- Start with one line "# <short title>".
- For each problem: restate it briefly under a "## " heading, list the given data, then solve it in clearly numbered steps, explaining the reason for each step.
- Finish each problem with a line "**Final answer:** ..." (translate the label into the output language).
- If something in the material is unreadable or ambiguous, say so and state the assumption you made.
- ${languageInstruction(ctx.language, 'of the solution')}

${MARKDOWN_RULES}`;
}

/** Strips a fence the model may wrap around the whole document. */
export function parseMarkdown(raw: string, maxChars = 30_000): string {
  let text = raw.trim();
  const fenced = text.match(/^```(?:markdown|md)?\s*\n([\s\S]*?)\n?```$/i);
  if (fenced?.[1]) {
    text = fenced[1].trim();
  }
  if (text.length === 0) {
    throw new Error('The AI returned an empty answer.');
  }
  return text.slice(0, maxChars);
}
