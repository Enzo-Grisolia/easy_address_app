import 'package:flutter/material.dart';

import '../models/address.dart';
import '../services/address_service.dart';

// Tela responsável por:
// 1. Criar um novo endereço
// 2. Editar um endereço existente
class AddressFormScreen extends StatefulWidget {
  // Recebe um endereço quando estamos editando.
  //
  // O "?" significa que pode ser null.
  //
  // Se for null:
  // → estamos criando um endereço novo.
  //
  // Se tiver um Address:
  // → estamos editando um endereço existente.
  final Address? address;

  const AddressFormScreen({super.key, this.address});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  // Instância do serviço que conversa com a API.
  final AddressService service = AddressService();

  // ============================================================
  // CONTROLLERS
  // ============================================================
  //
  // Cada TextEditingController controla um TextField.
  //
  // Podemos:
  // - Ler o que o usuário digitou usando .text
  // - Preencher o campo usando .text = "valor"

  final userNameController = TextEditingController();

  final streetController = TextEditingController();

  final neighborhoodController = TextEditingController();

  final cityController = TextEditingController();

  final stateController = TextEditingController();

  final zipCodeController = TextEditingController();

  final typeController = TextEditingController();

  // Controla o estado do botão Salvar.
  //
  // false = não está carregando
  // true = está salvando
  bool loading = false;

  // ============================================================
  // INIT STATE
  // ============================================================
  //
  // É executado quando a tela é criada.
  //
  // Aqui verificamos se recebemos um endereço.
  //
  // Se recebemos:
  // → estamos editando
  // → preenchemos os campos com os dados existentes.
  //
  // Se não recebemos:
  // → é um novo endereço
  // → os campos ficam vazios.

  @override
  void initState() {
    super.initState();

    // Recupera o endereço enviado para esta tela.
    final address = widget.address;

    // Verifica se existe um endereço.
    if (address != null) {
      // Preenche cada TextField com os dados
      // do endereço que será editado.

      userNameController.text = address.userName;

      streetController.text = address.street;

      neighborhoodController.text = address.neighborhood;

      cityController.text = address.city;

      stateController.text = address.state;

      zipCodeController.text = address.zipCode;

      typeController.text = address.type;
    }
  }

  // ============================================================
  // SAVE
  // ============================================================
  //
  // Esta função é chamada quando o usuário clica em "Salvar".
  //
  // Ela pode fazer duas coisas:
  //
  // NOVO ENDEREÇO:
  // → createAddress()
  // → POST
  //
  // EDITAR ENDEREÇO:
  // → updateAddress()
  // → PUT

  Future<void> save() async {
    // Ativa o estado de carregamento.
    //
    // Isso também desabilita o botão Salvar.
    setState(() {
      loading = true;
    });

    // Cria um objeto Address usando os valores
    // que estão atualmente nos TextFields.
    final address = Address(
      userName: userNameController.text,

      zipCode: zipCodeController.text,

      street: streetController.text,

      neighborhood: neighborhoodController.text,

      city: cityController.text,

      state: stateController.text,

      type: typeController.text,
    );

    try {
      // Verifica se estamos criando ou editando.

      if (widget.address == null) {
        // ======================================================
        // NOVO ENDEREÇO
        // ======================================================
        //
        // Se widget.address é null,
        // significa que não recebemos um endereço existente.
        //
        // Portanto, vamos criar um novo endereço.
        //
        // createAddress() normalmente faz um POST para a API.

        await service.createAddress(address);
      } else {
        // ======================================================
        // EDITAR ENDEREÇO
        // ======================================================
        //
        // Aqui widget.address NÃO é null.
        //
        // Portanto, estamos editando um endereço existente.
        //
        // Precisamos do ID desse endereço para dizer à API
        // qual registro queremos atualizar.
        //
        // O "!" informa ao Dart:
        // "Eu tenho certeza de que não é null aqui."

        await service.updateAddress(widget.address!.id!, address);
      }

      // Verifica se a tela ainda está montada.
      //
      // Isso evita problemas caso o usuário saia da tela
      // enquanto a operação estava acontecendo.
      if (!mounted) return;

      // Volta para a tela anterior.
      //
      // O "true" informa para a tela anterior
      // que o endereço foi salvo.
      Navigator.pop(context, true);
    } catch (error) {
      // Se acontecer algum erro, verificamos se a tela
      // ainda está montada.
      if (!mounted) return;

      // Para o carregamento.
      setState(() {
        loading = false;
      });

      // Mostra uma mensagem de erro na tela.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: $error')));
    }
  }

  // ============================================================
  // SEARCH ZIP CODE
  // ============================================================
  //
  // Busca os dados do endereço através do CEP.
  //
  // Exemplo:
  //
  // Usuário digita:
  // 01001-000
  //
  // O aplicativo consulta a API e preenche:
  // - Logradouro
  // - Bairro
  // - Cidade
  // - Estado

  Future<void> searchZipCode() async {
    // Pega o texto digitado no campo CEP.
    //
    // trim() remove espaços no começo e no final.
    final zipCode = zipCodeController.text.trim();

    // Verifica se o usuário deixou o CEP vazio.
    if (zipCode.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Informe um CEP')));

      // Para a execução da função.
      return;
    }

    try {
      // Consulta o serviço para buscar o endereço
      // correspondente ao CEP.
      final address = await service.getAddressByZipCode(zipCode);

      // Preenche os campos com os dados encontrados.

      streetController.text = address.street;

      neighborhoodController.text = address.neighborhood;

      cityController.text = address.city;

      stateController.text = address.state;
    } catch (error) {
      // Verifica se a tela ainda está disponível.
      if (!mounted) return;

      // Mostra o erro para o usuário.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao buscar CEP: $error')));
    }
  }

  // ============================================================
  // BUILD
  // ============================================================
  //
  // Monta a interface da tela.

  @override
  Widget build(BuildContext context) {
    // Verifica se estamos editando.
    //
    // true  → edição
    // false → novo endereço
    final editing = widget.address != null;

    return Scaffold(
      // ========================================================
      // APP BAR
      // ========================================================
      appBar: AppBar(
        // Se estiver editando:
        // "Editar endereço"
        //
        // Caso contrário:
        // "Novo endereço"
        title: Text(editing ? 'Editar endereço' : 'Novo endereço'),
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: SingleChildScrollView(
        // Espaçamento interno da tela.
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // ====================================================
            // NOME DO USUÁRIO
            // ====================================================
            TextField(
              controller: userNameController,
              decoration: const InputDecoration(labelText: 'Nome do usuário'),
            ),

            const SizedBox(height: 12),

            // ====================================================
            // CEP
            // ====================================================
            TextField(
              controller: zipCodeController,

              decoration: InputDecoration(
                labelText: 'CEP',

                hintText: '01001-000',

                // Ícone de pesquisa dentro do campo.
                suffixIcon: IconButton(
                  // Quando clicar na lupa,
                  // chama searchZipCode().
                  onPressed: searchZipCode,

                  icon: const Icon(Icons.search),
                ),
              ),

              // Abre teclado numérico.
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 12),

            // ====================================================
            // LOGRADOURO
            // ====================================================
            TextField(
              controller: streetController,

              decoration: const InputDecoration(labelText: 'Logradouro'),
            ),

            const SizedBox(height: 12),

            // ====================================================
            // BAIRRO
            // ====================================================
            TextField(
              controller: neighborhoodController,

              decoration: const InputDecoration(labelText: 'Bairro'),
            ),

            const SizedBox(height: 12),

            // ====================================================
            // CIDADE
            // ====================================================
            TextField(
              controller: cityController,

              decoration: const InputDecoration(labelText: 'Cidade'),
            ),

            const SizedBox(height: 12),

            // ====================================================
            // ESTADO
            // ====================================================
            TextField(
              controller: stateController,

              decoration: const InputDecoration(labelText: 'UF'),
            ),

            const SizedBox(height: 12),

            // ====================================================
            // TIPO
            // ====================================================
            TextField(
              controller: typeController,

              decoration: const InputDecoration(
                labelText: 'Tipo',

                hintText: 'Ex.: residencial',
              ),
            ),

            const SizedBox(height: 24),

            // ====================================================
            // BOTÃO SALVAR
            // ====================================================
            SizedBox(
              width: double.infinity,

              child: FilledButton(
                // Se loading == true:
                // → botão fica desabilitado.
                //
                // Se loading == false:
                // → chama save().
                onPressed: loading ? null : save,

                child: loading
                    // Enquanto estiver salvando,
                    // mostra um indicador de carregamento.
                    ? const SizedBox(
                        width: 20,
                        height: 20,

                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    // Quando não estiver carregando,
                    // mostra "Salvar".
                    : const Text('Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================
  //
  // Libera os TextEditingControllers quando a tela é destruída.
  //
  // Isso é importante para evitar consumo desnecessário
  // de memória.

  @override
  void dispose() {
    userNameController.dispose();

    streetController.dispose();

    neighborhoodController.dispose();

    cityController.dispose();

    stateController.dispose();

    zipCodeController.dispose();

    typeController.dispose();

    // Chama o dispose da classe pai.
    super.dispose();
  }
}
