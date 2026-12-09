import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:our_memoirs_codebase/app/routes/app_router.dart';
import 'package:our_memoirs_codebase/core/bloc/keyboard_cubit.dart';
import 'package:our_memoirs_codebase/core/session/session_cubit.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_button.dart';
import 'package:our_memoirs_codebase/core/widgets/ui/app_textfield.dart';

class SkipModal extends StatefulWidget {
  const SkipModal({super.key});

  @override
  State<SkipModal> createState() => _SkipModalState();
}

class _SkipModalState extends State<SkipModal> {
  static const String _expectedPin = '161370';
  final TextEditingController _passwordController = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      if (_errorText != null && mounted) {
        setState(() => _errorText = null);
      }
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final input = _passwordController.text.trim();
    if (input == _expectedPin) {
      context.read<SessionCubit>().adminBypass();
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go(AppRoutes.frameSelection);
        }
      });
    } else {
      setState(() {
        _errorText = 'Wrong Code';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextfield(
          controller: _passwordController,
          hintText: "Enter Code",
          onTap: () {
            try {
              context.read<KeyboardCubit>().showKeyboard(_passwordController);
            } catch (_) {}
          },
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            _errorText!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
        const SizedBox(height: 12),
        AppButton(label: "Submit", onTap: _handleSubmit, borderRadius: 100),
      ],
    );
  }
}
