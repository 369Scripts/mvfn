// Server-side chapter registry — IDs and titles only.
// Full lesson content lives in the frontend.

const chapters = [
  { id: 'moral-order', title: 'Moral Order' },
  { id: 'moral-integrity', title: 'Moral Integrity' },
  { id: 'moral-common-sense', title: 'Moral Common Sense' },
  { id: 'moral-values', title: 'Moral Values' },
  { id: 'moral-structure', title: 'Moral Structure' },
  { id: 'moral-vision', title: 'Moral Vision' },
  { id: 'moral-honesty', title: 'Moral Honesty' },
  { id: 'moral-guidance', title: 'Moral Guidance' },
  { id: 'moral-operation', title: 'Moral Operation' },
  { id: 'moral-function', title: 'Moral Function' },
  { id: 'moral-significance', title: 'Moral Significance' },
  { id: 'moral-relations', title: 'Moral Relations' },
  { id: 'moral-establishment', title: 'Moral Establishment' },
  { id: 'moral-sodality', title: 'Moral Sodality' },
  { id: 'moral-hood', title: 'Moral Hood' },
  { id: 'moral-communication', title: 'Moral Communication' },
  { id: 'moral-method', title: 'Moral Method' },
  { id: 'moral-character', title: 'Moral Character' },
  { id: 'moral-resistance', title: 'Moral Resistance' },
  { id: 'moral-organization', title: 'Moral Organization' },
];

const chapterMap = new Map(chapters.map(c => [c.id, c]));
const validChapterIds = new Set(chapters.map(c => c.id));

module.exports = { chapters, chapterMap, validChapterIds };
