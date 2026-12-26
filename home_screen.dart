
import 'package:flutter/material.dart';

import 'servicos.dart';
import 'novo_orcamento.dart';

// CORES DO ORÇAFÁCIL

const Color verdePrincipal = Color(0xFF167D54);
const Color verdeEscuro = Color(0xFF104D38);
const Color fundo = Color(0xFFF4F7F5);

// TELA INICIAL

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void abrirTela(BuildContext context, Widget tela) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => tela),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // LOGO
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: verdePrincipal,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.calculate_outlined,
                  size: 40,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'OrçaFácil',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: verdeEscuro,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Gerencie seus serviços e crie orçamentos '
                'de maneira simples e rápida.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'Menu principal',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: verdeEscuro,
                ),
              ),

              const SizedBox(height: 16),

              // NOVO ORÇAMENTO
              _cardMenu(
                icone: Icons.note_add_outlined,
                titulo: 'Novo orçamento',
                descricao: 'Selecione serviços e calcule valores.',
                aoClicar: () {
                  abrirTela(
                    context,
                    const NovoOrcamentoScreen(),
                  );
                },
              ),

              const SizedBox(height: 14),

              // CADASTRO DE SERVIÇOS
              _cardMenu(
                icone: Icons.miscellaneous_services_outlined,
                titulo: 'Serviços',
                descricao: 'Cadastre e gerencie seus serviços.',
                aoClicar: () {
                  abrirTela(
                    context,
                    const ServicosScreen(),
                  );
                },
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // CARD REUTILIZÁVEL DO MENU

  Widget _cardMenu({
    required IconData icone,
    required String titulo,
    required String descricao,
    required VoidCallback aoClicar,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: aoClicar,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2EA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icone,
                  color: verdePrincipal,
                  size: 28,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: verdeEscuro,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      descricao,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right,
                color: verdePrincipal,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
