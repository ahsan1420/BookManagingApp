import { Router } from 'express';
import Book from '../models/Book.js';
import { authRequired } from '../middleware/auth.js';

const router = Router();

// Create
router.post('/', authRequired, async (req, res) => {
  try {
    const data = { ...req.body, owner: req.userId };
    const created = await Book.create(data);
    res.status(201).json(created);
  } catch (e) {
    res.status(400).json({ message: e.message });
  }
});

// List by owner
router.get('/', authRequired, async (req, res) => {
  const books = await Book.find({ owner: req.userId }).sort({ createdAt: -1 });
  res.json(books);
});

// Get one
router.get('/:id', authRequired, async (req, res) => {
  const book = await Book.findOne({ _id: req.params.id, owner: req.userId });
  if (!book) return res.status(404).json({ message: 'Not found' });
  res.json(book);
});

// Update
router.put('/:id', authRequired, async (req, res) => {
  const updated = await Book.findOneAndUpdate(
    { _id: req.params.id, owner: req.userId },
    req.body,
    { new: true }
  );
  if (!updated) return res.status(404).json({ message: 'Not found' });
  res.json(updated);
});

// Delete
router.delete('/:id', authRequired, async (req, res) => {
  const removed = await Book.findOneAndDelete({ _id: req.params.id, owner: req.userId });
  if (!removed) return res.status(404).json({ message: 'Not found' });
  res.json({ success: true });
});

export default router;


