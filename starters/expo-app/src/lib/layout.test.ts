import { expect, test } from 'bun:test';
import { layoutMode } from './layout';

test('folded cover', () => {
  expect(layoutMode(320, 700)).toBe('folded');
});

test('normal phone', () => {
  expect(layoutMode(390, 844)).toBe('phone');
});

test('landscape phone', () => {
  expect(layoutMode(844, 390)).toBe('landscape');
});

test('unfolded window', () => {
  expect(layoutMode(1000, 700)).toBe('unfolded');
});
