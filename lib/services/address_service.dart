// Permite trabalhar com JSON.
//
// jsonEncode()  → transforma Dart em JSON
// jsonDecode()  → transforma JSON em Dart
import 'dart:convert';

// Biblioteca HTTP.
//
// É ela que permite fazer:
// GET, POST, PUT e DELETE.
import 'package:http/http.dart' as http;

import '../models/address.dart';

// ============================================================
// ADDRESS SERVICE
// ============================================================
//
// Esta classe é responsável por conversar com a API.
//
// A tela não precisa saber como fazer HTTP.
//
// Ela apenas chama:
//
// service.getAddresses()
// service.createAddress()
// service.updateAddress()
// service.deleteAddress()
//
// O AddressService cuida da comunicação com a API.

class AddressService {
  // ============================================================
  // URL BASE
  // ============================================================
  //
  // É a parte principal da URL da API.
  //
  // Exemplo:
  //
  // https://easy-address-app-15d989ca7c47.herokuapp.com

  static const String baseUrl =
      'https://easy-address-app-15d989ca7c47.herokuapp.com';

  // ============================================================
  // ENDPOINT
  // ============================================================
  //
  // É o caminho utilizado para trabalhar com endereços.
  //
  // Juntando:
  //
  // baseUrl + endpoint
  //
  // teremos:
  //
  // https://easy-address-app-15d989ca7c47.herokuapp.com/addresses

  static const String endpoint = '/addresses';

  // ============================================================
  // GET - BUSCAR TODOS OS ENDEREÇOS
  // ============================================================
  //
  // Faz uma requisição GET para buscar todos os endereços.

  Future<List<Address>> getAddresses() async {
    // Faz uma requisição HTTP GET.
    //
    // Uri.parse() transforma a String da URL
    // em um objeto Uri.
    final response = await http.get(Uri.parse('$baseUrl$endpoint'));

    // Verifica se a API respondeu com sucesso.
    //
    // HTTP 200 = OK
    if (response.statusCode == 200) {
      // Converte o JSON recebido da API.
      //
      // response.body é uma String.
      //
      // jsonDecode transforma essa String
      // em uma estrutura Dart.
      final List<dynamic> jsonList = jsonDecode(response.body);

      // Percorre cada item recebido da API.
      //
      // Para cada JSON:
      //
      // JSON → Address.fromJson() → Address
      //
      // No final teremos:
      //
      // List<Address>
      return jsonList.map((json) => Address.fromJson(json)).toList();
    }

    // Se não recebeu status 200,
    // significa que aconteceu algum problema.
    throw Exception('Erro ao carregar endereços');
  }

  // ============================================================
  // GET - BUSCAR UM ENDEREÇO PELO ID
  // ============================================================
  //
  // Exemplo:
  //
  // getAddressById(5)
  //
  // fará:
  //
  // GET /addresses/5

  Future<Address> getAddressById(int id) async {
    // Faz a requisição GET usando o ID.
    final response = await http.get(Uri.parse('$baseUrl$endpoint/$id'));

    // Se a API respondeu 200,
    // encontramos o endereço.
    if (response.statusCode == 200) {
      // Converte o JSON recebido
      // em um objeto Address.
      return Address.fromJson(jsonDecode(response.body));
    }

    // Caso contrário,
    // informa que o endereço não foi encontrado.
    throw Exception('Endereço não encontrado');
  }

  // ============================================================
  // POST - CRIAR ENDEREÇO
  // ============================================================
  //
  // O POST é usado para criar um novo endereço.
  //
  // Fluxo:
  //
  // Address
  //    ↓
  // toJson()
  //    ↓
  // JSON
  //    ↓
  // POST
  //    ↓
  // API

  Future<Address> createAddress(Address address) async {
    // Faz uma requisição POST.
    final response = await http.post(
      // URL:
      //
      // https://.../addresses
      Uri.parse('$baseUrl$endpoint'),

      // Informa para a API que estamos enviando JSON.
      headers: {'Content-Type': 'application/json'},

      // Converte o objeto Address em JSON.
      //
      // address.toJson()
      //        ↓
      // Map<String, dynamic>
      //
      // jsonEncode()
      //        ↓
      // String JSON
      body: jsonEncode(address.toJson()),
    );

    // A API pode retornar:
    //
    // 200 = OK
    // 201 = Created
    //
    // Os dois significam que a criação foi aceita.
    if (response.statusCode == 200 || response.statusCode == 201) {
      // Converte a resposta da API
      // novamente para Address.
      return Address.fromJson(jsonDecode(response.body));
    }

    // Se não foi 200 nem 201,
    // ocorreu um erro.
    throw Exception('Erro ao cadastrar endereço');
  }

  // ============================================================
  // PUT - ATUALIZAR ENDEREÇO
  // ============================================================
  //
  // ⭐ ESTA É A PARTE PRINCIPAL DA AULA.
  //
  // O PUT serve para atualizar um endereço existente.
  //
  // Recebemos:
  //
  // id      → qual endereço queremos atualizar
  // address → quais são os novos dados
  //
  // Exemplo:
  //
  // updateAddress(5, address)
  //
  // fará:
  //
  // PUT /addresses/5

  Future<Address> updateAddress(int id, Address address) async {
    // Faz uma requisição HTTP PUT.
    final response = await http.put(
      // Monta a URL usando o ID.
      //
      // Se id = 5:
      //
      // /addresses/5
      Uri.parse('$baseUrl$endpoint/$id'),

      // Informa que estamos enviando JSON.
      headers: {'Content-Type': 'application/json'},

      // Converte o Address para JSON.
      //
      // Address
      //    ↓
      // toJson()
      //    ↓
      // Map
      //    ↓
      // jsonEncode()
      //    ↓
      // JSON
      body: jsonEncode(address.toJson()),
    );

    // Se a API retornar 200,
    // significa que a atualização foi realizada.
    if (response.statusCode == 200) {
      // A API devolve o endereço atualizado.
      //
      // Convertemos o JSON recebido
      // novamente para Address.
      return Address.fromJson(jsonDecode(response.body));
    }

    // Se não recebeu 200,
    // aconteceu um erro na atualização.
    throw Exception('Erro ao atualizar endereço');
  }

  // ============================================================
  // DELETE - EXCLUIR ENDEREÇO
  // ============================================================
  //
  // Exclui um endereço pelo ID.
  //
  // Exemplo:
  //
  // deleteAddress(5)
  //
  // fará:
  //
  // DELETE /addresses/5

  Future<void> deleteAddress(int id) async {
    // Faz a requisição DELETE.
    final response = await http.delete(Uri.parse('$baseUrl$endpoint/$id'));

    // A API pode retornar:
    //
    // 200 = OK
    // 204 = No Content
    //
    // Os dois podem indicar que a exclusão foi realizada.
    if (response.statusCode != 200 && response.statusCode != 204) {
      // Se não foi 200 nem 204,
      // ocorreu um erro.
      throw Exception('Erro ao excluir endereço');
    }
  }

  // ============================================================
  // GET - BUSCAR ENDEREÇO PELO CEP
  // ============================================================
  //
  // Consulta um CEP para preencher automaticamente
  // os campos do endereço.

  Future<Address> getAddressByZipCode(String zipCode) async {
    // Faz uma requisição GET.
    //
    // Exemplo:
    //
    // GET /cep/01001-000
    final response = await http.get(Uri.parse('$baseUrl/cep/$zipCode'));

    // Se a API respondeu 200,
    // o CEP foi encontrado.
    if (response.statusCode == 200) {
      // Converte a resposta JSON.
      final json = jsonDecode(response.body);

      // Cria um objeto Address usando
      // os dados retornados pela API de CEP.
      //
      // Nesse caso, alguns campos não vêm
      // da API de CEP, então usamos String vazia.
      return Address(
        userName: '',

        zipCode: json['cep'] ?? '',

        street: json['logradouro'] ?? '',

        neighborhood: json['bairro'] ?? '',

        city: json['cidade'] ?? '',

        state: json['uf'] ?? '',

        type: '',
      );
    }

    // Se não encontrou o CEP,
    // lança um erro.
    throw Exception('CEP não encontrado');
  }
}
