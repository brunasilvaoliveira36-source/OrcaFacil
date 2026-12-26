
import 'package:flutter/material.dart';

// CORES DO ORÇAFÁCIL

const Color verdePrincipal = Color(0xFF167D54);
const Color verdeEscuro = Color(0xFF104D38);
const Color fundo = Color(0xFFF4F7F5);

// MODELO DE SERVIÇO

class Servico {
  final int id;
  String nome;
  double valor;

  Servico({
    required this.id,
    required this.nome,
    required this.valor,
  });
}

// LISTA TEMPORÁRIA DE SERVIÇOS

final List<Servico> listaServicos = [];

int proximoId = 1;

// FORMATAR VALOR EM REAIS

String formatarMoeda(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');

  final reais = partes[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );

  return 'R\$ $reais,${partes[1]}';
}

// TELA DE SERVIÇOS

class ServicosScreen extends StatefulWidget {
  const ServicosScreen({super.key});

  @override
  State<ServicosScreen> createState() =>
      _ServicosScreenState();
}

class _ServicosScreenState extends State<ServicosScreen> {

  List<Servico> servicos = [];

  @override
  void initState() {
    super.initState();
    carregarServicos();
  }

  // CARREGAR SERVIÇOS DA MEMÓRIA

  void carregarServicos() {
    setState(() {
      servicos = List.from(listaServicos);
    });
  }

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  // CADASTRAR OU EDITAR SERVIÇO

  Future<void> abrirFormulario({
    Servico? servico,
  }) async {

    final salvo = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FormularioServico(
        servico: servico,
      ),
    );

    if (!mounted) return;

    if (salvo == true) {
      carregarServicos();

      mostrarMensagem(
        servico == null
            ? 'Serviço cadastrado com sucesso!'
            : 'Serviço atualizado com sucesso!',
      );
    }
  }

  // EXCLUIR SERVIÇO

  Future<void> excluirServico(Servico servico) async {

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir serviço'),
          content: Text(
            'Deseja excluir o serviço "${servico.nome}"?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      listaServicos.removeWhere(
        (item) => item.id == servico.id,
      );

      servicos = List.from(listaServicos);
    });

    mostrarMensagem('Serviço excluído com sucesso.');
  }

  // INTERFACE PRINCIPAL

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,

      appBar: AppBar(
        title: const Text('Serviços'),
        backgroundColor: verdePrincipal,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Meus serviços',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: verdeEscuro,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Cadastre e gerencie os serviços e seus valores.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 20),

            // BOTÃO NOVO SERVIÇO

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(
                onPressed: () => abrirFormulario(),

                style: ElevatedButton.styleFrom(
                  backgroundColor: verdePrincipal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                icon: const Icon(Icons.add),

                label: const Text(
                  'Novo serviço',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Serviços cadastrados (${servicos.length})',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: servicos.isEmpty

                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.miscellaneous_services_outlined,
                            size: 64,
                            color: verdePrincipal,
                          ),

                          SizedBox(height: 12),

                          Text(
                            'Nenhum serviço cadastrado.',
                            style: TextStyle(fontSize: 16),
                          ),

                          SizedBox(height: 6),

                          Text(
                            'Toque em Novo serviço para começar.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    )

                  : ListView.separated(
                      itemCount: servicos.length,

                      separatorBuilder: (_, _) =>
                          const SizedBox(height: 10),

                      itemBuilder: (context, index) {

                        final servico = servicos[index];

                        return Card(
                          color: Colors.white,
                          elevation: 1,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),

                          child: Padding(
                            padding: const EdgeInsets.all(16),

                            child: Row(
                              children: [

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [

                                      Text(
                                        servico.nome,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        formatarMoeda(servico.valor),
                                        style: const TextStyle(
                                          color: verdeEscuro,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                IconButton(
                                  tooltip: 'Editar',

                                  onPressed: () =>
                                      abrirFormulario(
                                    servico: servico,
                                  ),

                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: verdeEscuro,
                                  ),
                                ),

                                IconButton(
                                  tooltip: 'Excluir',

                                  onPressed: () =>
                                      excluirServico(servico),

                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// FORMULÁRIO DE CADASTRO E EDIÇÃO

class FormularioServico extends StatefulWidget {

  final Servico? servico;

  const FormularioServico({
    super.key,
    this.servico,
  });

  @override
  State<FormularioServico> createState() =>
      _FormularioServicoState();
}

class _FormularioServicoState extends State<FormularioServico> {

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nomeController;
  late final TextEditingController valorController;

  bool gravando = false;

  // INICIALIZAR CONTROLADORES

  @override
  void initState() {
    super.initState();

    final servico = widget.servico;

    nomeController = TextEditingController(
      text: servico?.nome ?? '',
    );

    valorController = TextEditingController(
      text: servico == null
          ? ''
          : servico.valor
              .toStringAsFixed(2)
              .replaceAll('.', ','),
    );
  }

  @override
  void dispose() {
    nomeController.dispose();
    valorController.dispose();
    super.dispose();
  }

  // CONVERTER VALOR

  double? converterValor(String texto) {

    String valor = texto
        .trim()
        .replaceAll('R\$', '')
        .replaceAll(' ', '');

    if (valor.contains(',')) {
      valor = valor
          .replaceAll('.', '')
          .replaceAll(',', '.');
    }

    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(valor)) {
      return null;
    }

    final numero = double.tryParse(valor);

    if (numero == null || !numero.isFinite || numero <= 0) {
      return null;
    }

    return numero;
  }

  // SALVAR SERVIÇO NA MEMÓRIA

  void salvarServico() {

    if (gravando) return;

    final valido =
        _formKey.currentState?.validate() ?? false;

    if (!valido) return;

    final nome = nomeController.text.trim();
    final valor = converterValor(valorController.text);

    if (valor == null) return;

    setState(() => gravando = true);

    if (widget.servico == null) {

      listaServicos.add(
        Servico(
          id: proximoId++,
          nome: nome,
          valor: valor,
        ),
      );

    } else {

      widget.servico!
        ..nome = nome
        ..valor = valor;
    }

    Navigator.of(context).pop(true);
  }

  // INTERFACE DO FORMULÁRIO

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: !gravando,

      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),

        title: Text(
          widget.servico == null
              ? 'Novo serviço'
              : 'Editar serviço',

          style: const TextStyle(
            color: verdeEscuro,
            fontWeight: FontWeight.bold,
          ),
        ),

        content: SingleChildScrollView(
          child: Form(
            key: _formKey,

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                TextFormField(
                  controller: nomeController,
                  enabled: !gravando,

                  decoration: const InputDecoration(
                    labelText: 'Nome do serviço',
                    hintText: 'Ex.: Formatação',
                    prefixIcon: Icon(Icons.build_outlined),
                    border: OutlineInputBorder(),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Informe o nome do serviço';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: valorController,
                  enabled: !gravando,

                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  decoration: const InputDecoration(
                    labelText: 'Valor do serviço',
                    hintText: '150,00',
                    prefixText: 'R\$ ',
                    border: OutlineInputBorder(),
                  ),

                  validator: (value) {
                    if (converterValor(value ?? '') == null) {
                      return 'Informe um valor válido';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),

        actions: [

          TextButton(
            onPressed: gravando
                ? null
                : () => Navigator.of(context).pop(false),

            child: const Text('Cancelar'),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: verdePrincipal,
              foregroundColor: Colors.white,
            ),

            onPressed: gravando ? null : salvarServico,

            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
