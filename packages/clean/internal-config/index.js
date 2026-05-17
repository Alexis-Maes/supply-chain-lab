module.exports = {
  get: (key) => process.env[key] || null,
};
