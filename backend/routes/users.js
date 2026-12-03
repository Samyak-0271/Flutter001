const express = require('express');
const router = express.Router();
const db = require('../db');

// 1. GET - Fetch all users
router.get('/', (req, res) => {
    const sql = 'SELECT * FROM users';
    db.query(sql, (err, result) => {
        if (err) {
            return res.status(500).json({ error: err.message });
        }
        res.json(result);
    });
});

// 2. GET - Fetch user by ID
router.get('/:id', (req, res) => {
    const sql = 'SELECT * FROM users WHERE id = ?';
    db.query(sql, [req.params.id], (err, result) => {
        if (err) {
            return res.status(500).json({ error: err.message });
        }
        if (result.length === 0) {
            return res.status(404).json({
                message: 'User not found'
            });
        }
        res.json(result[0]);
    });
});

// 3. POST - Add a new user
router.post('/', (req, res) => {
    const { name, mobile } = req.body;
    const trimmedName = typeof name === 'string' ? name.trim() : '';
    const trimmedMobile = typeof mobile === 'string' ? mobile.trim() : '';

    if (!trimmedName || !trimmedMobile) {
        return res.status(400).json({
            message: 'Please provide name and mobile number'
        });
    }
    if (!/^\d{10}$/.test(trimmedMobile)) {
        return res.status(400).json({
            message: 'Mobile number must contain 10 digits'
        });
    }

    const sql = `
        INSERT INTO users (name, mobile)
        VALUES (?, ?)
    `;
    db.query(
        sql,
        [trimmedName, trimmedMobile],
        (err, result) => {
            if (err) {
                return res.status(500).json({
                    error: err.message
                });
            }
            res.status(201).json({
                message: 'User added successfully',
                id: result.insertId
            });
        }
    );
});

// 4. PUT - Update user details
router.put('/:id', (req, res) => {
    const { name, mobile } = req.body;
    const trimmedName = typeof name === 'string' ? name.trim() : '';
    const trimmedMobile = typeof mobile === 'string' ? mobile.trim() : '';

    if (!trimmedName || !trimmedMobile) {
        return res.status(400).json({
            message: 'Please provide name and mobile number'
        });
    }
    if (!/^\d{10}$/.test(trimmedMobile)) {
        return res.status(400).json({
            message: 'Mobile number must contain 10 digits'
        });
    }

    const sql = `
        UPDATE users
        SET name = ?, mobile = ?
        WHERE id = ?
    `;
    db.query(
        sql,
        [trimmedName, trimmedMobile, req.params.id],
        (err, result) => {
            if (err) {
                return res.status(500).json({
                    error: err.message
                });
            }
            if (result.affectedRows === 0) {
                return res.status(404).json({
                    message: 'User not found or no changes made'
                });
            }
            res.json({
                message: 'User updated successfully'
            });
        }
    );
});

// 5. DELETE - Delete user
router.delete('/:id', (req, res) => {
    const sql = 'DELETE FROM users WHERE id = ?';
    db.query(sql, [req.params.id], (err, result) => {
        if (err) {
            return res.status(500).json({
                error: err.message
            });
        }
        if (result.affectedRows === 0) {
            return res.status(404).json({
                message: 'User not found'
            });
        }
        res.json({
            message: 'User deleted successfully'
        });
    });
});

module.exports = router;
