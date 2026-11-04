const resource = GetParentResourceName();

export async function fetchNui(eventName, data) {
  const resp = await fetch(`https://${resource}/${eventName}`, {
    method: "post",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: JSON.stringify(data),
  });
  return await resp.json();
}

/** concept_ui's current look (colour, panels, corners, size), or null when it is not running. */
export async function fetchTheme() {
  try {
    const resp = await fetch("https://concept_ui/targetTheme", {
      method: "post",
      headers: { "Content-Type": "application/json; charset=UTF-8" },
      body: "{}",
    });
    const t = await resp.json();
    return t && typeof t === "object" ? t : null;
  } catch {
    return null;
  }
}
