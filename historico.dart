import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../database.dart';

// HISTÓRICO DE ORÇAMENTOS - ORÇAFÁCIL

class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  final db = DatabaseHelper.instance;

  static const verde = Color(0xFF167D54);
  static const fundo = Color(0xFFF4F7F5);

  List<Map<String, dynamic>> orcamentos = [];
  bool carregando = true;
  bool excluindo = false;

  @override
  void initState() {
    super.initState();
    carregarHistorico();
  }

    // CARREGAR HISTÓRICO
  
  Future<void> carregarHistorico() async {
    final lista = await db.listarOrcamentos();

    if (!mounted) return;

    setState(() {
      orcamentos = lista;
      carregando = false;
    });
  }

    // FORMATAR VALOR EM REAIS
  
  String moeda(int centavos) {
    return 'R\$ ${(centavos / 100).toStringAsFixed(2).replaceAll('.', ',')}';
  }

    // FORMATAR DATA
  
  String formatarData(String valor) {
    final data = DateTime.tryParse(valor);

    if (data == null) return valor;

    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year}';
  }

    // EXCLUIR ORÇAMENTO
  
  Future<void> excluirOrcamento(Map<String, dynamic> orcamento) async {
    if (excluindo) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red),
              SizedBox(width: 10),
              Expanded(child: Text('Excluir orçamento?')),
            ],
          ),
          content: Text(
            'Deseja realmente excluir o orçamento '
            '#${orcamento['id']} — ${orcamento['cliente']}?\n\n'
            'Essa ação não poderá ser desfeita.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    // Se cancelar, não altera o banco de dados.
    if (confirmar != true || !mounted) return;

    setState(() {
      excluindo = true;
    });

    try {
      // Exclui o orçamento e seus itens no banco.
      await db.excluirOrcamento(orcamento['id'] as int);

      if (!mounted) return;

      // Atualiza a lista após a exclusão.
      await carregarHistorico();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Orçamento excluído com sucesso!'),
          backgroundColor: verde,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível excluir o orçamento.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          excluindo = false;
        });
      }
    }
  }

  // VISUALIZAR DETALHES

  Future<void> abrirDetalhes(Map<String, dynamic> orcamento) async {
    final itens = await db.listarItensOrcamento(orcamento['id'] as int);

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text('Orçamento #${orcamento['id']}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Cliente: ${orcamento['cliente']}'),
                Text('Data: ${formatarData(orcamento['data'].toString())}'),
                const Divider(),
                const Text(
                  'Serviços',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                ...itens.map((item) {
                  final qtd = item['quantidade'] as int;
                  final valor = item['valor_unitario'] as int;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      '${item['nome_servico']}\n'
                      '$qtd × ${moeda(valor)} = ${moeda(qtd * valor)}',
                    ),
                  );
                }),

                const Divider(),

                Text('Subtotal: ${moeda(orcamento['subtotal'] as int)}'),
                Text('Desconto: ${moeda(orcamento['desconto'] as int)}'),

                const SizedBox(height: 8),

                Text(
                  'Total: ${moeda(orcamento['total'] as int)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: verde,
                  ),
                ),

                if ((orcamento['validade'] ?? '').toString().isNotEmpty)
                  Text('Validade: ${orcamento['validade']}'),

                if ((orcamento['observacao'] ?? '').toString().isNotEmpty)
                  Text('Observações: ${orcamento['observacao']}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Fechar'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: verde),
              onPressed: () {
                compartilhar(orcamento, itens);
              },
              icon: const Icon(Icons.share_outlined),
              label: const Text('Compartilhar'),
            ),
          ],
        );
      },
    );
  }

  // COMPARTILHAR ORÇAMENTO

  Future<void> compartilhar(
    Map<String, dynamic> orcamento,
    List<Map<String, dynamic>> itens,
  ) async {
    final texto = StringBuffer();

    texto.writeln('*ORÇAFÁCIL*');
    texto.writeln('Orçamento #${orcamento['id']}');
    texto.writeln('Cliente: ${orcamento['cliente']}');
    texto.writeln('Data: ${formatarData(orcamento['data'].toString())}');
    texto.writeln();
    texto.writeln('*Serviços:*');

    for (final item in itens) {
      final qtd = item['quantidade'] as int;
      final valor = item['valor_unitario'] as int;

      texto.writeln(
        '• ${item['nome_servico']} — '
        '$qtd × ${moeda(valor)} = ${moeda(qtd * valor)}',
      );
    }

    texto.writeln();
    texto.writeln('Subtotal: ${moeda(orcamento['subtotal'] as int)}');
    texto.writeln('Desconto: ${moeda(orcamento['desconto'] as int)}');
    texto.writeln('*Total: ${moeda(orcamento['total'] as int)}*');

    if ((orcamento['validade'] ?? '').toString().isNotEmpty) {
      texto.writeln('Validade: ${orcamento['validade']}');
    }

    if ((orcamento['observacao'] ?? '').toString().isNotEmpty) {
      texto.writeln('Observações: ${orcamento['observacao']}');
    }

    await SharePlus.instance.share(ShareParams(text: texto.toString()));
  }

  // TELA DO HISTÓRICO

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        title: const Text('Histórico'),
        backgroundColor: verde,
        foregroundColor: Colors.white,
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : orcamentos.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Nenhum orçamento salvo.'),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: carregarHistorico,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: orcamentos.length,
                itemBuilder: (context, index) {
                  final orcamento = orcamentos[index];

                  return Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE1F2E9),
                        child: Icon(Icons.receipt_long_outlined, color: verde),
                      ),
                      title: Text(
                        '#${orcamento['id']} — ${orcamento['cliente']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(formatarData(orcamento['data'].toString())),
                            const SizedBox(height: 4),
                            Text(
                              moeda(orcamento['total'] as int),
                              style: const TextStyle(
                                color: verde,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Botão de exclusão e seta de detalhes.
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Excluir orçamento',
                            onPressed: excluindo
                                ? null
                                : () => excluirOrcamento(orcamento),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),

                      onTap: () => abrirDetalhes(orcamento),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
