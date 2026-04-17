import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'confirmacao_screen.dart';

class CadastroUsuarioScreen extends StatefulWidget {
  const CadastroUsuarioScreen({super.key});

  @override
  State<CadastroUsuarioScreen> createState() => _CadastroUsuarioScreenState();
}

class _CadastroUsuarioScreenState extends State<CadastroUsuarioScreen> {
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _idadeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final FocusNode _nomeFocusNode = FocusNode();
  final FocusNode _idadeFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();

  final List<String> _sexos = ['Masculino', 'Feminino', 'Outro'];

  String? _sexoSelecionado;
  bool _aceitouTermos = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _idadeController.dispose();
    _emailController.dispose();
    _nomeFocusNode.dispose();
    _idadeFocusNode.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensagem),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _cadastrar() async {
    final nome = _nomeController.text.trim();
    final idadeTexto = _idadeController.text.trim();
    final email = _emailController.text.trim();

    if (nome.isEmpty) {
      _mostrarMensagem('Informe o nome.');
      return;
    }

    if (idadeTexto.isEmpty) {
      _mostrarMensagem('Informe a idade.');
      return;
    }

    int idade;

    try {
      idade = int.parse(idadeTexto);
    } catch (_) {
      _mostrarMensagem('A idade deve ser um número válido.');
      return;
    }

    if (idade < 18) {
      _mostrarMensagem('A idade deve ser maior ou igual a 18.');
      return;
    }

    if (email.isEmpty) {
      _mostrarMensagem('Informe o email.');
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _mostrarMensagem('Informe um email valido.');
      return;
    }

    if (_sexoSelecionado == null) {
      _mostrarMensagem('Selecione o sexo.');
      return;
    }

    if (!_aceitouTermos) {
      _mostrarMensagem('Você precisa aceitar os termos de uso.');
      return;
    }

    FocusScope.of(context).unfocus();

    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ConfirmacaoScreen(
          nome: nome,
          idade: idade,
          email: email,
          sexo: _sexoSelecionado!,
          aceitouTermos: _aceitouTermos,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastro de Usuário'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.84),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Preencha os campos abaixo',
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        color: Colors.blueGrey.shade900,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _nomeController,
                      focusNode: _nomeFocusNode,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _idadeFocusNode.requestFocus(),
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        hintText: 'Digite seu nome completo',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _idadeController,
                      focusNode: _idadeFocusNode,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _emailFocusNode.requestFocus(),
                      decoration: const InputDecoration(
                        labelText: 'Idade',
                        hintText: 'Digite sua idade',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      focusNode: _emailFocusNode,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'Digite seu e-mail',
                      ),
                    ),
                    const SizedBox(height: 16),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Sexo',
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sexoSelecionado,
                          isExpanded: true,
                          hint: const Text('Selecione o sexo'),
                          items: _sexos
                              .map(
                                (sexo) => DropdownMenuItem<String>(
                                  value: sexo,
                                  child: Text(sexo),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _sexoSelecionado = value;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: const Color(0xFFF7FAFF),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: _aceitouTermos,
                            onChanged: (value) {
                              setState(() {
                                _aceitouTermos = value ?? false;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: Text(
                                'Aceito os termos de uso',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _cadastrar,
                      child: const Text('Cadastrar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
