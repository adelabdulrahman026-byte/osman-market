import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/customer_password_service.dart';

void main() {
  test('numeric password recovery also rejects fewer than six digits',
      () async {
    final s = CustomerPasswordService();
    await s.request('01512345678', 'signup');
    await s.confirm(
        phone: '01512345678',
        purpose: 'signup',
        code: '123456',
        password: '123456',
        name: 'Test User');
    await s.request('01512345678', 'reset');
    await expectLater(
        s.confirm(
            phone: '01512345678',
            purpose: 'reset',
            code: '123456',
            password: '12345'),
        throwsException);
    await s.confirm(
        phone: '01512345678',
        purpose: 'reset',
        code: '123456',
        password: '654321');
    await expectLater(s.login('01512345678', '123456'), throwsException);
    expect((await s.login('01512345678', '654321')).phone, '01512345678');
  });
  test('six-digit numeric passwords allowed, shorter rejected', () async {
    final s = CustomerPasswordService();
    await s.request('01212345678', 'signup');
    await expectLater(
        s.confirm(
            phone: '01212345678',
            purpose: 'signup',
            code: '123456',
            password: '12345',
            name: 'Test User'),
        throwsException);
    await s.confirm(
        phone: '01212345678',
        purpose: 'signup',
        code: '123456',
        password: '123456',
        name: 'Test User');
    expect((await s.login('01212345678', '123456')).phone, '01212345678');
  });
  test('demo reset cannot move another phone account password', () async {
    final s = CustomerPasswordService();
    await s.request('01012345678', 'signup');
    await s.confirm(
        phone: '01012345678',
        purpose: 'signup',
        code: '123456',
        password: 'original-password',
        name: 'Test User');
    await s.request('01112345678', 'reset');
    await expectLater(
        s.confirm(
            phone: '01112345678',
            purpose: 'reset',
            code: '123456',
            password: 'replacement-password'),
        throwsException);
    await s.request('01012345678', 'reset');
    await s.confirm(
        phone: '01012345678',
        purpose: 'reset',
        code: '123456',
        password: 'replacement-password');
    await expectLater(
        s.login('01012345678', 'original-password'), throwsException);
    expect((await s.login('01012345678', 'replacement-password')).name,
        'Test User');
  });
  test('demo signup requires matching purpose, code and password rules',
      () async {
    final s = CustomerPasswordService();
    await expectLater(s.request('123', 'signup'), throwsException);
    await s.request('01012345678', 'signup');
    await expectLater(
        s.confirm(
            phone: '01012345678',
            purpose: 'reset',
            code: '123456',
            password: 'long-password-123',
            name: 'Test User'),
        throwsException);
    await expectLater(
        s.confirm(
            phone: '01012345678',
            purpose: 'signup',
            code: '000000',
            password: 'long-password-123',
            name: 'Test User'),
        throwsException);
    await s.confirm(
        phone: '01012345678',
        purpose: 'signup',
        code: '123456',
        password: 'long-password-123',
        name: 'Test User');
    await expectLater(s.login('01012345678', 'wrong'), throwsException);
    expect((await s.login('01012345678', 'long-password-123')).phone,
        '01012345678');
    await expectLater(
        s.confirm(
            phone: '01012345678',
            purpose: 'signup',
            code: '123456',
            password: 'long-password-123',
            name: 'Test User'),
        throwsException);
  });
}
