import 'dart:ui';
import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/di/service_locator.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/payment_method.dart';
import '../../core/utils/subscription_helpers.dart';
import '../../core/utils/category_ui.dart';
import '../../data/datasources/service_templates.dart';
import '../../data/models/service_template.dart';
import '../providers/subscription_provider.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/analytics_service.dart';
import '../../data/services/auth_service.dart';
import '../providers/currency_provider.dart';

class AddSubscriptionScreen extends ConsumerStatefulWidget {
  final Subscription? subscription;

  const AddSubscriptionScreen({super.key, this.subscription});

  @override
  ConsumerState<AddSubscriptionScreen> createState() =>
      _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState
    extends ConsumerState<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _serviceNameController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();

  SubscriptionCategory _selectedCategory = SubscriptionCategory.other;
  BillingCycle _billingCycle = BillingCycle.monthly;
  DateTime _startDate = DateTime.now();
  DateTime _renewalDate = DateTime.now().add(const Duration(days: 30));
  DateTime? _trialEndDate;
  String _currency = 'USD';
  bool _hasTrial = false;
  int _sharedWith = 1;
  PaymentMethod? _selectedPaymentMethod;
  DateTime? _cardExpiryDate;
  String? _cardColor;
  int _reminderDaysBefore = 3;


  @override
  void initState() {
    super.initState();
    _currency = ref.read(currencyProvider);
    _renewalDate =
        SubscriptionHelpers.calculateRenewalDate(_startDate, _billingCycle);

    if (widget.subscription != null) {
      _populateForm(widget.subscription!);
    }
  }

  void _populateForm(Subscription subscription) {
    _serviceNameController.text = subscription.serviceName;
    _costController.text = subscription.cost.toString();
    _selectedCategory = subscription.category;
    _billingCycle = subscription.billingCycle == BillingCycle.yearly
        ? BillingCycle.annual
        : subscription.billingCycle;
    _startDate = subscription.startDate;
    _renewalDate = subscription.renewalDate;
    _trialEndDate = subscription.trialEndDate;
    _hasTrial = subscription.trialEndDate != null;
    _currency = subscription.currency;
    _selectedPaymentMethod = subscription.paymentMethod;
    _notesController.text = subscription.usageNotes ?? '';
    _sharedWith = subscription.sharedWith;
    _reminderDaysBefore = subscription.reminderDaysBefore;
    _cardColor = subscription.cardColor;
  }

  @override
  void dispose() {
    _serviceNameController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updateRenewalDate() {
    setState(() {
      _renewalDate =
          SubscriptionHelpers.calculateRenewalDate(_startDate, _billingCycle);
    });
  }

  void _applyTemplate(ServiceTemplate template) {
    setState(() {
      _serviceNameController.text = template.name;
      if (template.typicalCost != null) {
        _costController.text = template.typicalCost!.toStringAsFixed(2);
      }
      // Normalize yearly -> annual since dropdown only has annual
      _billingCycle = template.defaultBillingCycle == BillingCycle.yearly
          ? BillingCycle.annual
          : template.defaultBillingCycle;
      _selectedCategory = template.category;
      _updateRenewalDate();
    });
  }

  Future<void> _pickTrialEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _trialEndDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _trialEndDate = picked);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _renewalDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _renewalDate = picked);
    }
  }

  Future<void> _saveSubscription() async {
    if (!_formKey.currentState!.validate()) return;

    // Check free tier limit
    if (widget.subscription == null) {
      final authService = getIt<AuthService>();
      final isPremium = await authService.isPremium();
      if (!isPremium) {
        final subscriptionsAsync = ref.read(subscriptionProvider);
        subscriptionsAsync.whenData((subscriptions) async {
          if (subscriptions.length >= AppConstants.freeTierMaxSubscriptions) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Free tier limit reached (${AppConstants.freeTierMaxSubscriptions} subscriptions). Upgrade to Premium for unlimited subscriptions.',
                  ),
                  action: SnackBarAction(
                    label: 'Upgrade',
                    onPressed: () {},
                  ),
                ),
              );
            }
            return;
          }
        });
      }
    }

    final cost = double.tryParse(_costController.text);
    if (cost == null || cost <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid cost')),
      );
      return;
    }

    final now = DateTime.now();
    final subscription = Subscription(
      id: widget.subscription?.id ?? const Uuid().v4(),
      serviceName: _serviceNameController.text.trim(),
      category: _selectedCategory,
      cost: cost,
      billingCycle: _billingCycle,
      startDate: _startDate,
      renewalDate: _renewalDate,
      trialEndDate: _hasTrial ? _trialEndDate : null,
      paymentMethod: _selectedPaymentMethod ?? const PaymentMethod(type: 'card'),
      currency: _currency,
      usageNotes:
          _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      isActive: true,
      sharedWith: _sharedWith,
      reminderDaysBefore: _reminderDaysBefore,
      cardColor: _cardColor,
      createdAt: widget.subscription?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (widget.subscription != null) {
        await ref
            .read(subscriptionProvider.notifier)
            .updateSubscription(subscription);
      } else {
        await ref
            .read(subscriptionProvider.notifier)
            .addSubscription(subscription);
      }

      // Schedule reminders (cancel old ones first on update)
      final notificationService = getIt<NotificationService>();
      if (widget.subscription != null) {
        await notificationService.cancelReminders(subscription.id);
      }
      await notificationService.scheduleSubscriptionReminders(subscription);

      // Log analytics
      final analyticsService = getIt<AnalyticsService>();
      if (widget.subscription != null) {
        await analyticsService
            .logSubscriptionUpdated(subscription.serviceName);
      } else {
        await analyticsService.logSubscriptionAdded(
          subscription.serviceName,
          subscription.category.name,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.subscription != null
                ? 'Subscription updated'
                : 'Subscription added'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save subscription. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: Stack(
        children: [
          // Scrollable content
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.only(
                top: 120,
                left: 24,
                right: 24,
                bottom: 120,
              ),
              children: [
                // 1. Service Name with Autocomplete
                _buildSectionLabel('SERVICE NAME'),
                const SizedBox(height: 8),
                Autocomplete<ServiceTemplate>(
                  optionsBuilder: (textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return const Iterable<ServiceTemplate>.empty();
                    }
                    return ServiceTemplates.search(textEditingValue.text).take(6);
                  },
                  displayStringForOption: (template) => template.name,
                  onSelected: (template) => _applyTemplate(template),
                  fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                    // Sync with our controller
                    if (_serviceNameController.text.isNotEmpty && controller.text.isEmpty) {
                      controller.text = _serviceNameController.text;
                    }
                    controller.addListener(() {
                      _serviceNameController.text = controller.text;
                    });
                    return TextFormField(
                      controller: controller,
                      focusNode: focusNode,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: context.colors.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search or type a service name',
                        hintStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: context.colors.outline.withValues(alpha: 0.6),
                        ),
                        prefixIcon: Icon(Icons.search_rounded, color: context.colors.onSurfaceVariant),
                        filled: true,
                        fillColor: context.colors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a service name';
                        }
                        return null;
                      },
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 8,
                        borderRadius: BorderRadius.circular(16),
                        color: context.colors.surfaceContainerLowest,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 280, maxWidth: 340),
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final template = options.elementAt(index);
                              return ListTile(
                                dense: true,
                                leading: Icon(
                                  CategoryUI.icon(template.category),
                                  color: CategoryUI.color(template.category),
                                  size: 22,
                                ),
                                title: Text(
                                  template.name,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  template.typicalCost != null
                                      ? '\$${template.typicalCost!.toStringAsFixed(2)}/${template.defaultBillingCycle.name}'
                                      : template.category.name,
                                  style: TextStyle(fontSize: 12, color: context.colors.onSurfaceVariant),
                                ),
                                onTap: () => onSelected(template),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 28),

                // 3. Price & Billing Cycle Grid
                Row(
                  children: [
                    // Price
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel('PRICE'),
                          SizedBox(height: 8),
                          TextFormField(
                            controller: _costController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: context.colors.onSurface,
                            ),
                            decoration: InputDecoration(
                              prefixText: '\$ ',
                              prefixStyle: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: context.colors.onSurface,
                              ),
                              filled: true,
                              fillColor: context.colors.surfaceContainerLow,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    // Billing Cycle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel('BILLING CYCLE'),
                          SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: context.colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<BillingCycle>(
                                value: _billingCycle,
                                isExpanded: true,
                                icon: Icon(Icons.keyboard_arrow_down_rounded,
                                  color: context.colors.onSurfaceVariant,
                                ),
                                dropdownColor: context.colors.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(16),
                                style: TextStyle(fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: context.colors.onSurface,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: BillingCycle.weekly,
                                    child: Text('Weekly'),
                                  ),
                                  DropdownMenuItem(
                                    value: BillingCycle.monthly,
                                    child: Text('Monthly'),
                                  ),
                                  DropdownMenuItem(
                                    value: BillingCycle.quarterly,
                                    child: Text('Quarterly'),
                                  ),
                                  DropdownMenuItem(
                                    value: BillingCycle.annual,
                                    child: Text('Yearly'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _billingCycle = value;
                                      _updateRenewalDate();
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 28),

                // 4. Next Billing Date
                _buildSectionLabel('NEXT BILLING DATE'),
                SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat('MMMM d, yyyy').format(_renewalDate),
                            style: TextStyle(fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: context.colors.onSurface,
                            ),
                          ),
                        ),
                        Icon(Icons.calendar_today_rounded,
                          size: 20,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // 5. Category Chips
                _buildSectionLabel('CATEGORY'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _buildCategoryChips(),
                ),

                SizedBox(height: 28),

                // 6. Payment Method
                _buildSectionLabel('PAYMENT METHOD'),
                SizedBox(height: 8),
                _buildPaymentMethodSection(),

                SizedBox(height: 28),

                // 7. Shared With
                _buildSectionLabel('SPLITTING COST'),
                SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.people_outline, color: context.colors.onSurfaceVariant, size: 22),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _sharedWith == 1 ? 'Just me' : 'Split between $_sharedWith people',
                          style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: context.colors.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _sharedWith > 1
                            ? () => setState(() => _sharedWith--)
                            : null,
                        icon: Icon(Icons.remove_circle_outline, size: 24),
                        color: context.colors.primary,
                        disabledColor: context.colors.outline.withOpacity(0.3),
                      ),
                      Text(
                        '$_sharedWith',
                        style: TextStyle(fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onSurface,
                        ),
                      ),
                      IconButton(
                        onPressed: _sharedWith < 10
                            ? () => setState(() => _sharedWith++)
                            : null,
                        icon: Icon(Icons.add_circle_outline, size: 24),
                        color: context.colors.primary,
                        disabledColor: context.colors.outline.withOpacity(0.3),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 28),

                // 7. Free Trial
                _buildSectionLabel('FREE TRIAL'),
                SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.card_giftcard_rounded, color: context.colors.onSurfaceVariant, size: 22),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Currently on a free trial',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: context.colors.onSurface,
                              ),
                            ),
                          ),
                          Switch(
                            value: _hasTrial,
                            onChanged: (value) {
                              setState(() {
                                _hasTrial = value;
                                if (value && _trialEndDate == null) {
                                  _trialEndDate = DateTime.now().add(const Duration(days: 7));
                                }
                              });
                            },
                            activeColor: context.colors.primary,
                          ),
                        ],
                      ),
                      if (_hasTrial) ...[
                        Divider(height: 1, color: context.colors.surfaceVariant),
                        GestureDetector(
                          onTap: _pickTrialEndDate,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              children: [
                                Icon(Icons.event_rounded, color: context.colors.onSurfaceVariant, size: 22),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Trial ends on',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Text(
                                  _trialEndDate != null
                                      ? DateFormat('MMM d, yyyy').format(_trialEndDate!)
                                      : 'Select date',
                                  style: TextStyle(fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: context.colors.primary,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.chevron_right, color: context.colors.onSurfaceVariant, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 9. Reminder
                _buildSectionLabel('REMINDER'),
                const SizedBox(height: 8),
                _buildReminderSection(),

                const SizedBox(height: 32),
              ],
            ),
          ),

          // Glassmorphic App Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  color: context.colors.surface.withOpacity(0.8),
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    bottom: 12,
                    left: 8,
                    right: 8,
                  ),
                  child: Row(
                    children: [
                      // Close button
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close_rounded,
                          color: context.colors.onSurface,
                          size: 24,
                        ),
                      ),
                      // Title
                      Expanded(
                        child: Text(
                          'New Subscription',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: context.colors.onSurface,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      // Transparent spacer
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom Save Button with gradient fade
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.colors.surface.withOpacity(0.0),
                    context.colors.surface.withOpacity(0.8),
                    context.colors.surface,
                  ],
                  stops: const [0.0, 0.3, 0.5],
                ),
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).padding.bottom + 16,
              ),
              child: GestureDetector(
                onTap: _saveSubscription,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                        context.colors.primary,
                        context.colors.primaryContainer,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: AppShadows.floatingShadow,
                  ),
                  child: Text(
                    'Save Subscription',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.colors.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PaymentMethod> _getSavedPaymentMethods() {
    final subs = ref.read(subscriptionProvider).value ?? [];
    final seen = <String>{};
    final methods = <PaymentMethod>[];
    for (final sub in subs) {
      final key = sub.paymentMethod.displayString;
      if (seen.add(key)) {
        methods.add(sub.paymentMethod);
      }
    }
    return methods;
  }

  Widget _buildPaymentMethodSection() {
    final savedMethods = _getSavedPaymentMethods();
    final cardCol = _parseHexColor(_cardColor);

    return GestureDetector(
      onTap: () => _showPaymentMethodPicker(savedMethods),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            if (cardCol != null) ...[
              Container(
                width: 32,
                height: 20,
                decoration: BoxDecoration(
                  color: cardCol,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.credit_card_rounded, color: Colors.white, size: 14),
              ),
            ] else
              Icon(
                _selectedPaymentMethod != null
                    ? _iconForPaymentType(_selectedPaymentMethod!.type)
                    : Icons.credit_card_rounded,
                color: context.colors.onSurfaceVariant,
                size: 22,
              ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedPaymentMethod?.displayString ?? 'Select payment method',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _selectedPaymentMethod != null
                          ? context.colors.onSurface
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (_cardExpiryDate != null)
                    Text(
                      'Expires ${DateFormat('MM/yy').format(_cardExpiryDate!)}',
                      style: TextStyle(fontSize: 12,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: context.colors.onSurfaceVariant, size: 20),
          ],
        ),
      ),
    );
  }

  IconData _iconForPaymentType(String type) {
    switch (type.toLowerCase()) {
      case 'paypal':
        return Icons.account_balance_wallet_rounded;
      case 'apple':
      case 'apple pay':
        return Icons.phone_iphone_rounded;
      case 'google':
      case 'google pay':
        return Icons.phone_android_rounded;
      case 'bank':
      case 'debit':
        return Icons.account_balance_rounded;
      default:
        return Icons.credit_card_rounded;
    }
  }

  void _showPaymentMethodPicker(List<PaymentMethod> savedMethods) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: context.colors.surfaceContainerLowest,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.colors.outline.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                ),
              ),
              SizedBox(height: 16),
              if (savedMethods.isNotEmpty) ...[
                Text(
                  'SAVED METHODS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                ...savedMethods.map((method) => _buildPaymentMethodTile(
                  method,
                  isSelected: _selectedPaymentMethod?.displayString == method.displayString,
                  onTap: () {
                    setState(() => _selectedPaymentMethod = method);
                    Navigator.pop(ctx);
                  },
                )),
                const SizedBox(height: 16),
              ],
              Text(
                'ADD NEW',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              _buildPaymentMethodTile(
                const PaymentMethod(type: 'card'),
                label: 'Add Card',
                icon: Icons.add_rounded,
                onTap: () {
                  Navigator.pop(ctx);
                  _showAddCardSheet();
                },
              ),
              _buildPaymentMethodTile(
                const PaymentMethod(type: 'paypal'),
                label: 'PayPal',
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = const PaymentMethod(type: 'paypal', displayName: 'PayPal');
                    _cardExpiryDate = null;
                  });
                  Navigator.pop(ctx);
                },
              ),
              _buildPaymentMethodTile(
                const PaymentMethod(type: 'apple'),
                label: 'Apple Pay',
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = const PaymentMethod(type: 'apple', displayName: 'Apple Pay');
                    _cardExpiryDate = null;
                  });
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(
    PaymentMethod method, {
    bool isSelected = false,
    String? label,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.secondaryContainer
              : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: context.colors.primary, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon ?? _iconForPaymentType(method.type),
              color: isSelected ? context.colors.primary : context.colors.onSurfaceVariant,
              size: 22,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                label ?? method.displayString,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? context.colors.primary : context.colors.onSurface,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: context.colors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  static const List<_CardColorOption> _cardColors = [
    _CardColorOption('Default', null),
    _CardColorOption('Midnight', '#1A1A2E'),
    _CardColorOption('Ocean', '#0077B6'),
    _CardColorOption('Forest', '#2D6A4F'),
    _CardColorOption('Berry', '#7B2D8E'),
    _CardColorOption('Sunset', '#E76F51'),
    _CardColorOption('Gold', '#B8860B'),
    _CardColorOption('Rose', '#C9184A'),
    _CardColorOption('Slate', '#475569'),
    _CardColorOption('Sky', '#0EA5E9'),
  ];

  Color? _parseHexColor(String? hex) {
    if (hex == null) return null;
    final buffer = StringBuffer();
    if (hex.length == 7) buffer.write('FF');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  void _showAddCardSheet() {
    final cardNameController = TextEditingController();
    DateTime? expiryDate;
    String? selectedColor = _cardColor;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: context.colors.surfaceContainerLowest,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.outline.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Add Card',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: cardNameController,
                  autofocus: true,
                  style: TextStyle(fontSize: 16, color: context.colors.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Card name (e.g. My Visa, Chase Sapphire)',
                    hintStyle: TextStyle(
                      fontSize: 16,
                      color: context.colors.outline.withValues(alpha: 0.6),
                    ),
                    prefixIcon: Icon(Icons.credit_card_rounded, color: context.colors.onSurfaceVariant),
                    filled: true,
                    fillColor: context.colors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now().add(const Duration(days: 365)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                      helpText: 'Card expiry date',
                    );
                    if (picked != null) {
                      setSheetState(() => expiryDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.event_rounded, color: context.colors.onSurfaceVariant, size: 22),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            expiryDate != null
                                ? 'Expires ${DateFormat('MM/yy').format(expiryDate!)}'
                                : 'Card expiry date (optional)',
                            style: TextStyle(
                              fontSize: 16,
                              color: expiryDate != null
                                  ? context.colors.onSurface
                                  : context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right, color: context.colors.onSurfaceVariant, size: 20),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12),
                // Card color picker
                Text(
                  'CARD COLOR (OPTIONAL)',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _cardColors.map((option) {
                    final isSelected = selectedColor == option.hex;
                    final color = option.hex != null
                        ? _parseHexColor(option.hex)!
                        : context.colors.surfaceContainerHigh;
                    return GestureDetector(
                      onTap: () => setSheetState(() => selectedColor = option.hex),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: context.colors.primary, width: 2.5)
                              : Border.all(color: context.colors.outline.withValues(alpha: 0.2), width: 1),
                        ),
                        child: isSelected
                            ? Icon(Icons.check, size: 18, color: option.hex != null ? Colors.white : context.colors.onSurface)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    final name = cardNameController.text.trim();
                    if (name.isEmpty) return;
                    setState(() {
                      _selectedPaymentMethod = PaymentMethod(
                        type: 'card',
                        displayName: name,
                      );
                      _cardExpiryDate = expiryDate;
                      _cardColor = selectedColor;
                    });
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [context.colors.primary, context.colors.primaryContainer],
                      ),
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'Add Card',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: context.colors.onSurfaceVariant,
      ),
    );
  }

  Widget _buildReminderSection() {
    final options = [1, 2, 3, 5, 7, 14];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_active_outlined, color: context.colors.onSurfaceVariant, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Remind me before',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: context.colors.onSurface,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: options.contains(_reminderDaysBefore) ? _reminderDaysBefore : 3,
                isDense: true,
                dropdownColor: context.colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                style: TextStyle(fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: context.colors.primary,
                ),
                items: options.map((days) => DropdownMenuItem(
                  value: days,
                  child: Text('$days ${days == 1 ? 'day' : 'days'}'),
                )).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _reminderDaysBefore = value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCategoryChips() {
    return SubscriptionCategory.values.map((category) {
      final isSelected = _selectedCategory == category;

      return GestureDetector(
        onTap: () => setState(() => _selectedCategory = category),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? context.colors.secondaryContainer
                : context.colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CategoryUI.icon(category),
                size: 16,
                color: isSelected
                    ? context.colors.onSecondaryFixed
                    : context.colors.onSurfaceVariant,
              ),
              SizedBox(width: 6),
              Text(
                category.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? context.colors.onSecondaryFixed
                      : context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}

class _CardColorOption {
  final String name;
  final String? hex;

  const _CardColorOption(this.name, this.hex);
}
