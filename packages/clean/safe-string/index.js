exports.capitalize = (s) => s.charAt(0).toUpperCase() + s.slice(1);
exports.trim = (s) => s.trim();
exports.truncate = (s, max, suffix = "...") =>
  s.length > max ? s.slice(0, max) + suffix : s;
exports.slugify = (s) =>
  s.toLowerCase().replace(/\s+/g, "-").replace(/[^a-z0-9-]/g, "");
