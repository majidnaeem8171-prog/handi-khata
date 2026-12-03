import 'package:flutter_test/flutter_test.dart';
import 'package:handi_khata/core/constants/app_constants.dart';
import 'package:handi_khata/core/utilities/khata_calculator.dart';
import 'package:handi_khata/data/models/expense_model.dart';
import 'package:handi_khata/data/models/payment_model.dart';

void main() {
  group('KhataCalculator & Five Members', () {
    test('contains exact five default members', () {
      final members = AppConstants.defaultMembers();
      expect(members.length, 5);
      expect(
        members.map((m) => m.name).toList(),
        [
          'Shahbram Lala',
          'Shahid Dasti',
          'Ehtasham Tabish',
          'Majid',
          'Shakir',
        ],
      );
    });

    test('contains 14 default shopping categories with Urdu labels', () {
      final categories = AppConstants.defaultCategories();
      expect(categories.length, 14);
      for (final category in categories) {
        expect(category.nameUr.trim().isNotEmpty, isTrue);
      }
    });

    test('calculates equal split totals without mixing expenses and payments',
        () {
      final members = AppConstants.defaultMembers();
      final now = DateTime.utc(2026, 3, 1);

      final expenses = [
        ExpenseModel(
          id: 'e1',
          groupId: AppConstants.defaultGroupId,
          memberId: members[0].id,
          purchasedById: members[0].id,
          paidById: members[0].id,
          creatorId: members[0].id,
          itemName: 'Chicken',
          categoryId: 'cat_chicken',
          categoryName: 'Chicken',
          quantity: 2,
          unit: 'kg',
          unitPrice: 750,
          totalAmount: 1500,
          purchaseDate: now,
          createdAt: now,
          updatedAt: now,
          idempotencyKey: 'k1',
        ),
        ExpenseModel(
          id: 'e2',
          groupId: AppConstants.defaultGroupId,
          memberId: members[1].id,
          purchasedById: members[1].id,
          paidById: members[1].id,
          creatorId: members[1].id,
          itemName: 'Rice',
          categoryId: 'cat_rice',
          categoryName: 'Rice',
          quantity: 5,
          unit: 'kg',
          totalAmount: 1000,
          purchaseDate: now,
          createdAt: now,
          updatedAt: now,
          idempotencyKey: 'k2',
        ),
      ];

      final payments = [
        PaymentModel(
          id: 'p1',
          groupId: AppConstants.defaultGroupId,
          memberId: members[0].id,
          creatorId: members[0].id,
          amount: 1000,
          paymentDate: now,
          paymentMethod: 'Cash',
          createdAt: now,
          updatedAt: now,
          idempotencyKey: 'pk1',
        ),
      ];

      final summary = KhataCalculator.calculate(
        members: members,
        expenses: expenses,
        payments: payments,
        mode: CalculationMode.equalSplit,
      );

      expect(summary.totalExpenses, 2500);
      expect(summary.totalPayments, 1000);
      expect(summary.outstandingBalance, 1500);

      // Equal share per member = 2500 / 5 = 500
      final shahbram = summary.memberSummaries[0];
      expect(shahbram.expenseShare, 500);
      expect(shahbram.totalPayments, 1000);
      expect(shahbram.remainingBalance, -500); // Advance
      expect(shahbram.hasAdvance, isTrue);

      final shahid = summary.memberSummaries[1];
      expect(shahid.expenseShare, 500);
      expect(shahid.totalPayments, 0);
      expect(shahid.remainingBalance, 500); // Payable
      expect(shahid.hasPayable, isTrue);
    });

    test('calculates individual expense tracking mode accurately', () {
      final members = AppConstants.defaultMembers();
      final now = DateTime.utc(2026, 3, 1);

      final expenses = [
        ExpenseModel(
          id: 'e1',
          groupId: AppConstants.defaultGroupId,
          memberId: members[2].id,
          purchasedById: members[2].id,
          paidById: members[2].id,
          creatorId: members[2].id,
          itemName: 'Milk',
          categoryId: 'cat_milk',
          categoryName: 'Milk',
          quantity: 3,
          unit: 'liter',
          totalAmount: 660,
          purchaseDate: now,
          createdAt: now,
          updatedAt: now,
          idempotencyKey: 'k3',
        ),
      ];

      final payments = [
        PaymentModel(
          id: 'p2',
          groupId: AppConstants.defaultGroupId,
          memberId: members[2].id,
          creatorId: members[2].id,
          amount: 400,
          paymentDate: now,
          paymentMethod: 'EasyPaisa',
          createdAt: now,
          updatedAt: now,
          idempotencyKey: 'pk2',
        ),
      ];

      final summary = KhataCalculator.calculate(
        members: members,
        expenses: expenses,
        payments: payments,
        mode: CalculationMode.individualTracking,
      );

      final ehtasham = summary.memberSummaries[2];
      expect(ehtasham.expenseShare, 660);
      expect(ehtasham.totalPayments, 400);
      expect(ehtasham.remainingBalance, 260);
      expect(summary.memberSummaries[0].expenseShare, 0);
    });
  });
}
