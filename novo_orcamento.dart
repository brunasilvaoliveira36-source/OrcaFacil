
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'servicos.dart';

// Número de destino do WhatsApp.
// Código do país + DDD + número.
const numeroWhatsApp = 'SEUNUMERO';

class NovoOrcamentoScreen extends StatefulWidget {
  const NovoOrcamentoScreen({super.key});

  @override
  State<NovoOrcamentoScreen> createState() =>
      _NovoOrcamentoScreenState();
}

class _NovoOrcamentoScreenState extends State<NovoOrcamentoScreen> {

  // CORES DO ORÇAFÁCIL

  static const verde = Color(0xFF167D54);
  static const verdeEscuro = Color(0xFF104D38);

  // CONTROLLERS

  final clienteController = TextEditingController();
  final descontoController = TextEditingController(text: '0');
  final validadeController = TextEditingController();
  final observacaoController = TextEditingController();

  // VARIÁVEIS

  List<Servico> servicosDisponiveis = [];

  final List<Map<String, dynamic>> itens = [];

  bool enviando = false;

  // CARREGAR SERVIÇOS

  @override
  void initState() {
    super.initState();
    carregarServicos();
  }

  void carregarServicos() {
    setState(() {
      servicosDisponiveis = List.from(listaServicos);
    });
  }

  // CONVERTER VALOR PARA CENTAVOS

  int? converterCentavos(String valor) {
    final numero = double.tryParse(
      valor.trim().replaceAll(',', '.'),
    );

    if (numero == null ||
        !numero.isFinite ||
        numero < 0) {
      return null;
    }

    return (numero * 100).round();
  }

  // FORMATAR MOEDA

  String moeda(int centavos) {
    return 'R\$ ${(centavos / 100).toStringAsFixed(2).replaceAll('.', ',')}';
  }

  // CÁLCULOS DO ORÇAMENTO

  int get subtotal => itens.fold<int>(
    0,
    (soma, item) =>
        soma +
        (item['quantidade'] as int) *
        (item['valor'] as int),
  );

  int get desconto =>
      converterCentavos(descontoController.text) ?? 0;

  int get total => subtotal - desconto;

  // MENSAGENS

  void mostrarMensagem(String mensagem) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  // ADICIONAR SERVIÇO AO ORÇAMENTO

  void adicionarServico(Servico servico) {
    setState(() {
      final existente = itens.indexWhere(
        (item) => item['id'] == servico.id,
      );

      if (existente >= 0) {
        itens[existente]['quantidade'] =
            (itens[existente]['quantidade'] as int) + 1;
      } else {
        itens.add({
          'id': servico.id,
          'nome': servico.nome,
          'valor': (servico.valor * 100).round(),
          'quantidade': 1,
        });
      }
    });
  }

  // SELECIONAR SERVIÇO

  Future<void> selecionarServico() async {

    carregarServicos();

    if (servicosDisponiveis.isEmpty) {
      mostrarMensagem(
        'Nenhum serviço cadastrado. '
        'Cadastre um serviço na tela de serviços.',
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,

      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.60,

          child: Column(
            children: [

              const Padding(
                padding: EdgeInsets.all(16),

                child: Text(
                  'Selecionar serviço',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: verdeEscuro,
                  ),
                ),
              ),

              const Divider(),

              Expanded(
                child: ListView.builder(
                  itemCount: servicosDisponiveis.length,

                  itemBuilder: (context, index) {

                    final servico =
                        servicosDisponiveis[index];

                    final valorCentavos =
                        (servico.valor * 100).round();

                    return ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE1F2E9),
                        child: Icon(
                          Icons.build_outlined,
                          color: verde,
                        ),
                      ),

                      title: Text(servico.nome),

                      subtitle: Text(
                        moeda(valorCentavos),
                      ),

                      trailing: const Icon(
                        Icons.add_circle_outline,
                        color: verde,
                      ),

                      onTap: () {
                        adicionarServico(servico);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ALTERAR QUANTIDADE

  void alterarQuantidade(int index, int alteracao) {
    setState(() {
      final quantidade =
          (itens[index]['quantidade'] as int) + alteracao;

      if (quantidade <= 0) {
        itens.removeAt(index);
      } else {
        itens[index]['quantidade'] = quantidade;
      }
    });
  }

  // ENVIAR ORÇAMENTO PELO WHATSAPP

  Future<void> enviarWhatsApp() async {

    if (enviando) return;

    if (clienteController.text.trim().isEmpty) {
      mostrarMensagem('Informe o nome do cliente.');
      return;
    }

    if (itens.isEmpty) {
      mostrarMensagem('Adicione pelo menos um serviço.');
      return;
    }

    final valorDesconto =
        descontoController.text.trim().isEmpty
            ? 0
            : converterCentavos(descontoController.text);

    if (valorDesconto == null ||
        valorDesconto > subtotal) {
      mostrarMensagem(
        'Informe um desconto válido, até o subtotal.',
      );
      return;
    }

    if (!RegExp(r'^55\d{10,11}$').hasMatch(numeroWhatsApp)) {
      mostrarMensagem(
        'Configure o número de WhatsApp no código.',
      );
      return;
    }

    setState(() => enviando = true);

    try {

          // 1. MONTAR MENSAGEM DO WHATSAPP
    
      final mensagem = StringBuffer()
        ..writeln('*ORÇAMENTO – ORÇAFÁCIL*')
        ..writeln()
        ..writeln(
          'Cliente: ${clienteController.text.trim()}',
        )
        ..writeln()
        ..writeln('*Serviços:*');

      for (final item in itens) {

        final quantidade = item['quantidade'] as int;
        final valor = item['valor'] as int;

        mensagem.writeln(
          '• $quantidade x ${item['nome']} — '
          '${moeda(quantidade * valor)}',
        );
      }

      mensagem
        ..writeln()
        ..writeln('Subtotal: ${moeda(subtotal)}')
        ..writeln('Desconto: ${moeda(valorDesconto)}')
        ..writeln(
          '*Total: ${moeda(subtotal - valorDesconto)}*',
        );

      if (validadeController.text.trim().isNotEmpty) {
        mensagem.writeln(
          'Validade: ${validadeController.text.trim()}',
        );
      }

      if (observacaoController.text.trim().isNotEmpty) {
        mensagem.writeln(
          'Observações: ${observacaoController.text.trim()}',
        );
      }

      // 2. ABRIR WHATSAPP

      final link = Uri.https(
        'wa.me',
        '/$numeroWhatsApp',
        {
          'text': mensagem.toString(),
        },
      );

      final abriu = await launchUrl(
        link,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (abriu) {
        mostrarMensagem(
          'Orçamento preparado para compartilhar pelo WhatsApp!',
        );
      } else {
        mostrarMensagem(
          'Não foi possível abrir o WhatsApp.',
        );
      }

    } catch (e) {

      if (!mounted) return;

      mostrarMensagem(
        'Erro ao abrir o WhatsApp: $e',
      );

    } finally {

      if (mounted) {
        setState(() => enviando = false);
      }
    }
  }

  // ESTILIZAÇÃO DOS CAMPOS

  InputDecoration campo(String titulo, IconData icone) {
    return InputDecoration(
      labelText: titulo,
      prefixIcon: Icon(icone, color: verde),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  // LINHA DO RESUMO

  Widget linhaResumo(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Text(titulo),

          Text(
            valor,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: verdeEscuro,
            ),
          ),
        ],
      ),
    );
  }

  // FINALIZAR CONTROLLERS

  @override
  void dispose() {
    clienteController.dispose();
    descontoController.dispose();
    validadeController.dispose();
    observacaoController.dispose();

    super.dispose();
  }

  // TELA DO NOVO ORÇAMENTO

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),

      appBar: AppBar(
        title: const Text('Novo orçamento'),
        backgroundColor: verde,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [

          // NOME DO CLIENTE

          TextField(
            controller: clienteController,
            decoration: campo(
              'Nome do cliente',
              Icons.person_outline,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Serviços adicionados',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: verdeEscuro,
            ),
          ),

          const SizedBox(height: 12),

          // LISTA DE SERVIÇOS

          if (itens.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),

              child: Text(
                'Nenhum serviço adicionado.',
              ),
            ),

          ...List.generate(itens.length, (index) {

            final item = itens[index];

            final quantidade =
                item['quantidade'] as int;

            final valor = item['valor'] as int;

            return Card(
              color: Colors.white,

              child: Padding(
                padding: const EdgeInsets.all(14),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Row(
                      children: [

                        Expanded(
                          child: Text(
                            item['nome'] as String,

                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),

                        IconButton(
                          onPressed: () {
                            setState(() {
                              itens.removeAt(index);
                            });
                          },

                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),

                    Text(
                      '${moeda(valor)} por unidade',
                    ),

                    Row(
                      children: [

                        IconButton(
                          onPressed: () =>
                              alterarQuantidade(index, -1),

                          icon: const Icon(
                            Icons.remove_circle_outline,
                          ),
                        ),

                        Text('$quantidade'),

                        IconButton(
                          onPressed: () =>
                              alterarQuantidade(index, 1),

                          icon: const Icon(
                            Icons.add_circle_outline,
                          ),
                        ),

                        const Spacer(),

                        Text(
                          moeda(valor * quantidade),

                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: verde,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),

          // ADICIONAR SERVIÇOS

          OutlinedButton.icon(
            onPressed: enviando ? null : selecionarServico,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar serviço'),
          ),

          const SizedBox(height: 24),

          // DESCONTO

          TextField(
            controller: descontoController,

            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),

            onChanged: (_) => setState(() {}),

            decoration: campo(
              'Desconto em R\$',
              Icons.discount_outlined,
            ),
          ),

          const SizedBox(height: 14),

          // VALIDADE

          TextField(
            controller: validadeController,

            decoration: campo(
              'Validade (ex.: 7 dias)',
              Icons.event_outlined,
            ),
          ),

          const SizedBox(height: 14),

          // OBSERVAÇÕES

          TextField(
            controller: observacaoController,
            maxLines: 3,

            decoration: campo(
              'Observações',
              Icons.notes,
            ),
          ),

          const SizedBox(height: 24),

          // RESUMO DO ORÇAMENTO

          Card(
            color: Colors.white,

            child: Padding(
              padding: const EdgeInsets.all(18),

              child: Column(
                children: [

                  linhaResumo(
                    'Subtotal',
                    moeda(subtotal),
                  ),

                  linhaResumo(
                    'Desconto',
                    moeda(desconto),
                  ),

                  const Divider(),

                  linhaResumo(
                    'Total',
                    moeda(total < 0 ? 0 : total),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ENVIAR PELO WHATSAPP

          SizedBox(
            height: 54,

            child: FilledButton.icon(

              style: FilledButton.styleFrom(
                backgroundColor: verde,
              ),

              onPressed: enviando
                  ? null
                  : enviarWhatsApp,

              icon: const Icon(Icons.send_outlined),

              label: Text(
                enviando
                    ? 'Abrindo WhatsApp...'
                    : 'Enviar pelo WhatsApp',
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
