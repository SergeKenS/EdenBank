// lib/features/transfers/Transfer_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../core/constants/AppConstants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/phone_input_field.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _pinController = TextEditingController();

  bool _isLoading = false;
  int _currentStep = 0;

  // Mock data
  final double _availableBalance = 125000.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _recipientController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Nouveau transfert'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          // Balance disponible
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: AppTheme.primaryGreen,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solde disponible',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatXOF(_availableBalance),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textSecondary,
              tabs: const [
                Tab(text: 'Compte EdenBank'),
                Tab(text: 'Mobile Money'),
                Tab(text: 'QR Code'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildBankTransferForm(),
                _buildMobileMoneyForm(),
                _buildQRPaymentForm(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBankTransferForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_currentStep == 0) ...[
              _buildTransferDetailsForm(),
            ] else if (_currentStep == 1) ...[
              _buildConfirmationStep(),
            ] else ...[
              _buildPinVerificationStep(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTransferDetailsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Détails du transfert',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 24),

        // Destinataire
        TextFormField(
          controller: _recipientController,
          decoration: const InputDecoration(
            labelText: 'Numéro de compte ou téléphone',
            hintText: 'NE001234567890 ou +227 90 12 34 56',
            prefixIcon: Icon(Icons.account_circle),
          ),
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Veuillez saisir un destinataire';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Montant
        TextFormField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Montant',
            hintText: '0',
            prefixIcon: Icon(Icons.attach_money),
            suffixText: 'XOF',
          ),
          validator: (value) {
            if (value?.isEmpty ?? true) {
              return 'Veuillez saisir un montant';
            }
            final amount = double.tryParse(value!);
            if (amount == null || amount <= 0) {
              return 'Montant invalide';
            }
            if (amount > _availableBalance) {
              return 'Solde insuffisant';
            }
            if (amount > AppConstants.maxSingleTransfer) {
              return 'Montant max: ${CurrencyFormatter.formatXOF(AppConstants.maxSingleTransfer)}';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Description (optionnelle)
        TextFormField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'Description (optionnelle)',
            hintText: 'Motif du transfert',
            prefixIcon: Icon(Icons.description),
          ),
          maxLines: 2,
        ),

        const SizedBox(height: 32),

        CustomButton(
          text: 'Continuer',
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              setState(() => _currentStep = 1);
            }
          },
        ),
      ],
    );
  }

  Widget _buildConfirmationStep() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final fees = _calculateFees(amount);
    final total = amount + fees;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Confirmation',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 24),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildConfirmationRow('Destinataire', _recipientController.text),
                const Divider(),
                _buildConfirmationRow('Montant', CurrencyFormatter.formatXOF(amount)),
                const Divider(),
                _buildConfirmationRow('Frais', CurrencyFormatter.formatXOF(fees)),
                const Divider(),
                _buildConfirmationRow(
                  'Total',
                  CurrencyFormatter.formatXOF(total),
                  isTotal: true,
                ),
                if (_descriptionController.text.isNotEmpty) ...[
                  const Divider(),
                  _buildConfirmationRow('Description', _descriptionController.text),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 32),

        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Retour',
                isSecondary: true,
                onPressed: () => setState(() => _currentStep = 0),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                text: 'Confirmer',
                onPressed: () => setState(() => _currentStep = 2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPinVerificationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Vérification',
          style: Theme.of(context).textTheme.titleLarge,
        ),

        const SizedBox(height: 24),

        Text(
          'Veuillez saisir votre code PIN pour confirmer le transfert',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 32),

        PinCodeTextField(
          appContext: context,
          length: AppConstants.pinLength,
          controller: _pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          pinTheme: PinTheme(
            shape: PinCodeFieldShape.box,
            borderRadius: BorderRadius.circular(8),
            fieldHeight: 56,
            fieldWidth: 56,
            activeFillColor: Colors.white,
            inactiveFillColor: Colors.grey.shade50,
            selectedFillColor: Colors.white,
            activeColor: AppTheme.primaryGreen,
            inactiveColor: Colors.grey.shade300,
            selectedColor: AppTheme.primaryGreen,
          ),
          enableActiveFill: true,
          onChanged: (value) {},
          onCompleted: (value) {
            _processTransfer();
          },
        ),

        const SizedBox(height: 32),

        CustomButton(
          text: 'Valider le transfert',
          onPressed: _pinController.text.length == AppConstants.pinLength
              ? _processTransfer
              : null,
          isLoading: _isLoading,
        ),

        const SizedBox(height: 16),

        CustomButton(
          text: 'Annuler',
          isSecondary: true,
          onPressed: _isLoading ? null : () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  Widget _buildConfirmationRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? AppTheme.primaryGreen : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileMoneyForm() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.phone_android,
            size: 64,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'Mobile Money',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Bientôt disponible',
            style: TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRPaymentForm() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.qr_code_scanner,
            size: 64,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'Paiement QR',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Bientôt disponible',
            style: TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  double _calculateFees(double amount) {
    // Frais simplifiés pour la démo
    if (amount <= 10000) return 100;
    if (amount <= 50000) return 250;
    if (amount <= 100000) return 500;
    return 1000;
  }

  Future<void> _processTransfer() async {
    setState(() => _isLoading = true);

    try {
      // Simuler le traitement
      await Future.delayed(const Duration(seconds: 3));

      if (mounted) {
        // Succès
        _showSuccessDialog();
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Erreur lors du transfert');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: AppTheme.success,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Transfert réussi !',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Votre transfert a été effectué avec succès',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Fermer dialog
              Navigator.of(context).pop(); // Retour dashboard
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}