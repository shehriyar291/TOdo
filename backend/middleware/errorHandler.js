function errorHandler(err, req, res, next) {
  console.error(`[Error] ${err.message}`, err.stack);

  if (err.status === 400 || err.type === 'validation') {
    return res.status(400).json({ error: err.message || 'Bad request' });
  }

  if (err.status === 404) {
    return res.status(404).json({ error: err.message || 'Resource not found' });
  }

  res.status(err.status || 500).json({
    error: err.message || 'Internal server error',
  });
}

module.exports = errorHandler;
