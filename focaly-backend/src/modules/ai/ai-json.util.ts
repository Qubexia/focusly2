/** Best-effort JSON parse for model output: strips fences, salvages truncation. */
export function parseModelJson(raw: string): Record<string, unknown> {
  const cleaned = raw
    .trim()
    .replace(/^```(?:json)?\s*/i, '')
    .replace(/\s*```$/i, '')
    .trim();

  const candidates = [cleaned];
  const objectMatch = cleaned.match(/\{[\s\S]*/);
  if (objectMatch && objectMatch[0] !== cleaned) {
    candidates.push(objectMatch[0]);
  }

  for (const candidate of candidates) {
    try {
      const parsed: unknown = JSON.parse(candidate);
      if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
        return parsed as Record<string, unknown>;
      }
      if (Array.isArray(parsed)) {
        return { items: parsed };
      }
    } catch {
      const salvaged = salvageTruncatedJson(candidate);
      if (salvaged !== candidate) {
        try {
          return JSON.parse(salvaged) as Record<string, unknown>;
        } catch {
          // try the next candidate
        }
      }
    }
  }

  throw new Error('The AI returned invalid JSON.');
}

/**
 * Closes a JSON document that was cut off mid-stream: drops the unfinished
 * trailing element, then balances brackets in the order they were opened.
 */
export function salvageTruncatedJson(text: string): string {
  let s = text.trim();

  // Walk the string once to learn where the last complete element ended.
  const stack: string[] = [];
  let inString = false;
  let escaped = false;
  let lastSafe = -1;
  let safeStack: string[] = [];
  for (let i = 0; i < s.length; i++) {
    const ch = s[i];
    if (inString) {
      if (escaped) escaped = false;
      else if (ch === '\\') escaped = true;
      else if (ch === '"') inString = false;
      continue;
    }
    if (ch === '"') inString = true;
    else if (ch === '{' || ch === '[') stack.push(ch);
    else if (ch === '}' || ch === ']') {
      stack.pop();
      lastSafe = i;
      safeStack = [...stack];
    } else if (ch === ',') {
      lastSafe = i - 1;
      safeStack = [...stack];
    }
  }

  if (!inString && stack.length === 0) {
    return s;
  }

  if (lastSafe >= 0) {
    s = s.slice(0, lastSafe + 1).replace(/,\s*$/, '');
  }
  const open = lastSafe >= 0 ? safeStack : stack;
  for (let i = open.length - 1; i >= 0; i--) {
    s += open[i] === '{' ? '}' : ']';
  }
  return s;
}

export function asText(value: unknown): string {
  if (value === null || value === undefined) return '';
  if (typeof value === 'string' || typeof value === 'number' || typeof value === 'boolean') {
    return String(value);
  }
  return '';
}
