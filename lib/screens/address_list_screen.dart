// Importa os componentes visuais do Flutter,
// como Scaffold, AppBar, ListTile, IconButton etc.
import 'package:flutter/material.dart';

// Importa o modelo Address.
// É ele que representa um endereço no aplicativo.
import '../models/address.dart';

// Importa o serviço responsável por conversar com a API.
import '../services/address_service.dart';

// Importa a tela do formulário de endereço.
// Essa tela é usada tanto para criar quanto para editar.
import 'address_form_screen.dart';

// ============================================================
// TELA DE LISTAGEM DE ENDEREÇOS
// ============================================================

class AddressListScreen extends StatefulWidget {
  const AddressListScreen({super.key});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

// ============================================================
// STATE DA TELA
// ============================================================

class _AddressListScreenState extends State<AddressListScreen> {
  // Cria uma instância do serviço.
  //
  // É através desse objeto que vamos:
  // - buscar endereços
  // - criar endereços
  // - editar endereços
  // - excluir endereços
  final AddressService service = AddressService();

  // Lista que vai armazenar os endereços recebidos da API.
  //
  // Inicialmente começa vazia.
  List<Address> addresses = [];

  // Controla se a tela está carregando os dados.
  //
  // true  = está carregando
  // false = terminou de carregar
  bool loading = true;

  // ==========================================================
  // INIT STATE
  // ==========================================================
  //
  // Executado uma vez quando a tela é criada.

  @override
  void initState() {
    super.initState();

    // Assim que a tela abre,
    // buscamos os endereços na API.
    loadAddresses();
  }

  // ==========================================================
  // BUSCAR ENDEREÇOS
  // ==========================================================
  //
  // Essa função faz o GET dos endereços.

  Future<void> loadAddresses() async {
    // Ativa o carregamento.
    setState(() {
      loading = true;
    });

    try {
      // Chama o serviço para buscar os endereços.
      //
      // Aqui normalmente acontece uma requisição GET.
      final result = await service.getAddresses();

      // Atualiza a lista com os dados recebidos.
      setState(() {
        addresses = result;
        loading = false;
      });
    } catch (error) {
      // Se acontecer algum erro,
      // encerra o carregamento.
      setState(() {
        loading = false;
      });

      // Verifica se a tela ainda está montada.
      if (!mounted) return;

      // Mostra uma mensagem de erro para o usuário.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: $error')));
    }
  }

  // ==========================================================
  // EXCLUIR ENDEREÇO
  // ==========================================================
  //
  // Essa função:
  //
  // 1. Pergunta se o usuário realmente quer excluir.
  // 2. Se confirmar, chama o DELETE da API.
  // 3. Atualiza a lista.

  Future<void> deleteAddress(Address address) async {
    // Abre uma caixa de confirmação.
    //
    // O resultado será:
    //
    // true  → usuário confirmou
    // false → usuário cancelou
    // null  → diálogo foi fechado
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          // Título do diálogo.
          title: const Text('Excluir endereço'),

          // Mensagem apresentada ao usuário.
          content: const Text('Deseja realmente excluir este endereço?'),

          actions: [
            // Botão Cancelar.
            TextButton(
              onPressed: () {
                // Fecha o diálogo retornando false.
                Navigator.pop(context, false);
              },

              child: const Text('Cancelar'),
            ),

            // Botão Excluir.
            FilledButton(
              onPressed: () {
                // Fecha o diálogo retornando true.
                Navigator.pop(context, true);
              },

              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    // Verifica duas coisas:
    //
    // 1. O usuário confirmou?
    // 2. O endereço possui ID?
    //
    // Se alguma dessas condições não for atendida,
    // não fazemos nada.
    if (confirmed != true || address.id == null) {
      return;
    }

    try {
      // Chama o serviço para excluir o endereço.
      //
      // Aqui normalmente acontece um DELETE.
      //
      // O ID informa para a API qual endereço
      // deve ser excluído.
      await service.deleteAddress(address.id!);

      // Depois de excluir,
      // buscamos novamente a lista.
      loadAddresses();
    } catch (error) {
      // Verifica se a tela ainda existe.
      if (!mounted) return;

      // Mostra o erro.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: $error')));
    }
  }

  // ==========================================================
  // EDITAR ENDEREÇO
  // ==========================================================
  //
  // Recebe o endereço que o usuário escolheu editar.
  //
  // Abre o formulário passando esse endereço.
  //
  // O AddressFormScreen vai perceber que recebeu um Address
  // e vai funcionar como tela de edição.

  Future<void> editAddress(Address address) async {
    // Abre a tela AddressFormScreen.
    final result = await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) {
          // Passamos o endereço para o formulário.
          //
          // Isso é o que permite editar os dados existentes.
          return AddressFormScreen(address: address);
        },
      ),
    );

    // Quando voltamos da tela de formulário,
    // verificamos se ela retornou true.
    //
    // O formulário retorna true quando o endereço
    // foi salvo com sucesso.
    if (result == true) {
      // Atualiza a lista para mostrar os dados novos.
      loadAddresses();
    }
  }

  // ==========================================================
  // CRIAR ENDEREÇO
  // ==========================================================
  //
  // Abre o formulário sem passar um endereço.
  //
  // Portanto:
  //
  // AddressFormScreen()
  //
  // significa:
  //
  // "Quero criar um novo endereço."

  Future<void> createAddress() async {
    // Abre a tela de formulário.
    final result = await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) {
          // Não passamos address.
          //
          // Portanto widget.address será null
          // no AddressFormScreen.
          return const AddressFormScreen();
        },
      ),
    );

    // Se o formulário retornar true,
    // significa que o endereço foi criado.
    if (result == true) {
      // Atualiza a lista.
      loadAddresses();
    }
  }

  // ==========================================================
  // BUILD
  // ==========================================================
  //
  // Monta a interface da tela.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ========================================================
      // APP BAR
      // ========================================================
      appBar: AppBar(title: const Text('Easy Address')),

      // ========================================================
      // BOTÃO DE ADICIONAR
      // ========================================================
      //
      // O botão "+" chama createAddress().
      //
      // Isso abre o formulário para criar um endereço.
      floatingActionButton: FloatingActionButton(
        onPressed: createAddress,

        child: const Icon(Icons.add),
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: loading
          // Enquanto os dados estão sendo carregados,
          // mostramos um indicador de progresso.
          ? const Center(child: CircularProgressIndicator())
          // Depois que terminou o carregamento,
          // mostramos a lista.
          : RefreshIndicator(
              // Permite atualizar a lista puxando a tela para baixo.
              //
              // Ao fazer o gesto de refresh,
              // chama loadAddresses().
              onRefresh: loadAddresses,

              child: ListView.builder(
                // Quantidade de itens que serão exibidos.
                itemCount: addresses.length,

                // Constrói cada endereço da lista.
                itemBuilder: (context, index) {
                  // Pega o endereço correspondente
                  // à posição atual da lista.
                  final address = addresses[index];

                  // ==================================================
                  // LIST TILE
                  // ==================================================
                  //
                  // Cada endereço será representado por um ListTile.

                  return ListTile(
                    // Ícone que aparece no lado esquerdo.
                    leading: const CircleAvatar(child: Icon(Icons.location_on)),

                    // Mostra o nome da rua.
                    title: Text(address.street),

                    // Mostra cidade, estado e CEP.
                    subtitle: Text(
                      '${address.city} - ${address.state}\n'
                      '${address.zipCode}',
                    ),

                    // Como o subtitle possui duas linhas,
                    // usamos isThreeLine para dar espaço adequado.
                    isThreeLine: true,

                    // =================================================
                    // BOTÕES EDITAR E EXCLUIR
                    // =================================================
                    trailing: Row(
                      // Faz o Row ocupar apenas o espaço necessário.
                      //
                      // Sem isso, o Row poderia tentar ocupar
                      // todo o espaço disponível.
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        // =================================================
                        // BOTÃO EDITAR
                        // =================================================
                        IconButton(
                          onPressed: () {
                            // Chama a função de edição
                            // passando o endereço selecionado.
                            editAddress(address);
                          },

                          icon: const Icon(Icons.edit),
                        ),

                        // =================================================
                        // BOTÃO EXCLUIR
                        // =================================================
                        IconButton(
                          onPressed: () {
                            // Chama a função de exclusão
                            // passando o endereço selecionado.
                            deleteAddress(address);
                          },

                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
