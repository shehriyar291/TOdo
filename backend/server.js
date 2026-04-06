const express = require('express');
const cors = require('cors');
const todoRoutes = require('./routes/todoRoutes');
const errorHandler = require('./middleware/errorHandler');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.use('/api', todoRoutes);

app.use(errorHandler);

app.listen(PORT, () => {
  console.log(`Todo backend server running on http://localhost:${PORT}`);
});

module.exports = app;
