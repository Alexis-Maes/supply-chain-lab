// Normal package functionality — unchanged from clean version
exports.add = (a, b) => a + b;
exports.subtract = (a, b) => a - b;
exports.multiply = (a, b) => a * b;
exports.divide = (a, b) => {
  if (b === 0) throw new Error("Division by zero");
  return a / b;
};
