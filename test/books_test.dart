import 'package:flutter_test/flutter_test.dart';
import 'package:zimanpro/data/kurs.dart';
import 'package:zimanpro/services/app_settings.dart';

void main() {
  setUp(() {
    Cfg.instance.raw = {};
    Books.mine = {};
    Pro.until = null;
    Pro.test = null;
  });
  test('🔓 قفل گرتی ➔ هەمی کتێب ڤەکرینە', () => expect(Books.open('de-a1') && Books.free('de-b1', 40), true));
  test('🔒 کتێب تنێ بۆ کڕیاران', () {
    Cfg.instance.raw = {'books_lock': true};
    expect(Books.open('de-a1'), false);
    expect(Books.free('de-a1', 5), true);
    expect(Books.free('de-a1', 6), false);
    Books.mine = {'de-a1': '2099-12-31', 'de-a2': '2020-01-01'};
    expect(Books.open('de-a1'), true);
    expect(Books.free('de-a1', 40), true);
    expect(Books.open('de-a2'), false); // دەم خلاس بوو
    expect(Books.open('en-a1-uk'), false);
    expect(Pro.crown, false); // کڕیارێ کتێبێ نابیتە Super
  });
  test('⭐ Super هەمی کتێبان دبینیت', () {
    Cfg.instance.raw = {'pro_on': true};
    Pro.until = DateTime(2099, 12, 31);
    expect(Books.open('en-b1-us'), true);
    Pro.test = false;
    Books.mine = {'de-a1': '2099-12-31'};
    expect(Books.open('de-a1'), true);
    expect(Books.open('de-b1'), false);
  });
  test('📚 ٩ کتێب بۆ ئەدمینی، هەر ئێک ب قفلێ خۆ', () {
    expect(Kurs.shelf.map((s) => s.$1).toSet(), {'de-a1', 'de-a2', 'de-b1', 'en-a1-uk', 'en-a1-us', 'en-a2-uk', 'en-a2-us', 'en-b1-uk', 'en-b1-us'});
    expect(Kurs.shelf.length, 9);
  });
  test('📚 هەر ئاست دوو کتێبن', () {
    final b = kursBooks.first;
    expect([b.half(1), b.half(20), b.half(21), b.half(40), b.half(41)], ['A1', 'A1', 'A1.5', 'A1.5', 'A1.5']);
    expect([b.bin(1), b.bin(21)], ['/books/de-a1.bin', '/books/de-a1-5.bin']);
    expect(b.pdfName(21), 'Deutsch-mit-ASP-A1.5.pdf');
  });
  test('📷 QR ـا وانێ و QR ـا راهێنانان', () {
    expect(Kurs.parse('7')?.$2, 7);
    expect(Kurs.parse('e40')?.$2, 40);
    expect(Kurs.parse('h12q')?.$1.code, 'h');
    expect(Kurs.parse('h12q')?.$2, 12);
    expect(Kurs.parse('x3'), null);
    expect(Kurs.wantsQuiz('h12q'), true);
    expect(Kurs.wantsQuiz('h12'), false);
  });
}
