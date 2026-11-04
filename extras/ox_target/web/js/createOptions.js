import { fetchNui } from "./fetchNui.js";

const optionsWrapper = document.getElementById("options-wrapper");

function onClick() {
  // when NUI focus drops after a click, the hover never releases
  this.style.pointerEvents = "none";
  fetchNui("select", [this.targetType, this.targetId, this.zoneId]);
  setTimeout(() => (this.style.pointerEvents = "auto"), 100);
}

const safeColour = (c) => (typeof c === "string" && /^(#[0-9a-f]{3,8}|rgba?\([\d\s.,%]+\)|[a-z]+)$/i.test(c.trim()) ? c.trim() : null);
const safeIcon = (c) => (typeof c === "string" ? c.replace(/[^a-z0-9 -]/gi, "") : "");

export function createOptions(type, data, id, zoneId) {
  if (data.hide) return;

  const option = document.createElement("div");
  option.className = "option";
  option.style.setProperty("--i", optionsWrapper.children.length);

  const icon = document.createElement("span");
  icon.className = "option-icon";
  const i = document.createElement("i");
  i.className = `fa-fw ${safeIcon(data.icon) || "fa-solid fa-circle"}`;
  const colour = safeColour(data.iconColor);
  if (colour) icon.style.setProperty("--ic", colour);
  icon.appendChild(i);

  const label = document.createElement("p");
  label.className = "option-label";
  label.textContent = data.label ?? "";

  option.append(icon, label);
  option.targetType = type;
  option.targetId = id;
  option.zoneId = zoneId;
  option.addEventListener("click", onClick);
  optionsWrapper.appendChild(option);
}
