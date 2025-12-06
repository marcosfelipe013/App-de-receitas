import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove qualquer caractere que não seja dígito
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Limita a 8 dígitos (ddmmyyyy)
    final limited = digitsOnly.length > 8 ? digitsOnly.substring(0, 8) : digitsOnly;

    // Formata como dd/mm/aaaa
    String formatted;
    if (limited.length <= 2) {
      formatted = limited;
    } else if (limited.length <= 4) {
      formatted = '${limited.substring(0, 2)}/${limited.substring(2)}';
    } else {
      formatted = '${limited.substring(0, 2)}/${limited.substring(2, 4)}/${limited.substring(4)}';
    }

    // Posiciona o cursor ao fim do texto formatado
    final selectionIndex = formatted.length;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final emailCtrl = TextEditingController();
  final birthCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  /// Valida se a data está em formato dd/mm/aaaa e é válida
  bool _isValidDate(String dateStr) {
    if (!RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(dateStr)) {
      return false;
    }

    final parts = dateStr.split('/');
    final day = int.tryParse(parts[0]) ?? 0;
    final month = int.tryParse(parts[1]) ?? 0;
    final year = int.tryParse(parts[2]) ?? 0;

    // Validar intervalo básico
    if (day < 1 || day > 31 || month < 1 || month > 12 || year < 1900) {
      return false;
    }

    // Validar dias do mês
    final daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    
    // Verificar se é ano bissexto
    if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
      daysInMonth[1] = 29;
    }

    if (day > daysInMonth[month - 1]) {
      return false;
    }

    // Verificar se não é data futura (não pode ter nascido no futuro)
    final now = DateTime.now();
    final birthDate = DateTime(year, month, day);
    if (birthDate.isAfter(now)) {
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastro')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 8),
            TextField(
              controller: birthCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [_DateInputFormatter()],
              decoration: const InputDecoration(
                labelText: 'Data de nascimento (dd/mm/aaaa)',
                hintText: 'dd/mm/aaaa',
              ),
            ),
            const SizedBox(height: 8),
            TextField(controller: passCtrl, decoration: const InputDecoration(labelText: 'Senha'), obscureText: true),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final email = emailCtrl.text.trim();
                final birth = birthCtrl.text.trim();
                final pass = passCtrl.text;
                
                if (email.isEmpty || birth.isEmpty || pass.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Preencha todos os campos')),
                  );
                  return;
                }

                // Validar formato da data
                if (!_isValidDate(birth)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Data inválida. Use o formato dd/mm/aaaa')),
                  );
                  return;
                }

                // Validar email básico
                if (!email.contains('@')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Email inválido')),
                  );
                  return;
                }

                final ok = auth.register(email, birth, pass);
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Email já cadastrado')),
                  );
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Conta criada com sucesso')),
                );
                Navigator.pop(context);
              },
              child: const Text('Criar conta'),
            ),
          ],
        ),
      ),
    );
  }
}
