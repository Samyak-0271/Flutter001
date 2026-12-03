const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();

app.use(cors());
app.use(express.json());

app.use('/users', require('./routes/users'));

app.get('/', (req, res) => {
    res.send('ChatBox API is running!');
});

app.listen(3000, () => {
    console.log('Server running on port 3000');
});