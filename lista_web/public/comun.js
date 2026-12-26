export const $ = (id) => document.getElementById(id);
export const escapar = (s) => String(s).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
