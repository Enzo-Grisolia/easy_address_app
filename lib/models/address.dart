// Esta classe representa um endereço dentro do aplicativo.
//
// Ela serve como um "modelo" (Model).
// Ou seja, é usada para guardar os dados de um endereço
// de uma forma organizada dentro do Flutter.
class Address {
  // ID do endereço.
  //
  // O "?" significa que esse valor pode ser nulo (null).
  // Isso é útil porque, quando estamos criando um novo endereço,
  // ele ainda pode não ter um ID.
  final int? id;

  // Nome do usuário que possui o endereço.
  final String userName;

  // CEP do endereço.
  final String zipCode;

  // Nome da rua/logradouro.
  final String street;

  // Bairro.
  final String neighborhood;

  // Cidade.
  final String city;

  // Estado (UF).
  final String state;

  // Tipo do endereço.
  final String type;

  // Construtor da classe.
  //
  // "required" significa que esses valores precisam
  // ser informados quando criamos um Address.
  //
  // O "this.id" não é required porque o ID pode ser nulo.
  Address({
    this.id,
    required this.userName,
    required this.zipCode,
    required this.street,
    required this.neighborhood,
    required this.city,
    required this.state,
    required this.type,
  });

  // ============================================================
  // FROM JSON
  // ============================================================
  //
  // Este método transforma um JSON recebido da API
  // em um objeto da classe Address.
  //
  // Exemplo:
  //
  // A API pode devolver:
  //
  // {
  //   "id": 1,
  //   "nomeUsuario": "João",
  //   "cep": "06000-000",
  //   "logradouro": "Rua A",
  //   "bairro": "Centro",
  //   "cidade": "Osasco",
  //   "uf": "SP",
  //   "tipo": "Casa"
  // }
  //
  // O fromJson pega esses valores e cria um Address.
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      // Pega o ID que veio da API.
      id: json['id'],

      // "nomeUsuario" da API será armazenado
      // na propriedade "userName" do nosso objeto.
      //
      // "?? ''" significa:
      // se o valor vier como null, usamos uma String vazia.
      userName: json['nomeUsuario'] ?? '',

      // CEP vindo da API.
      zipCode: json['cep'] ?? '',

      // Logradouro vindo da API.
      street: json['logradouro'] ?? '',

      // Bairro vindo da API.
      neighborhood: json['bairro'] ?? '',

      // Cidade vindo da API.
      city: json['cidade'] ?? '',

      // Estado vindo da API.
      state: json['uf'] ?? '',

      // Tipo do endereço vindo da API.
      type: json['tipo'] ?? '',
    );
  }

  // ============================================================
  // TO JSON
  // ============================================================
  //
  // Este método faz o caminho contrário do fromJson.
  //
  // O fromJson faz:
  //
  // JSON -> Address
  //
  // O toJson faz:
  //
  // Address -> JSON
  //
  // Isso é necessário quando queremos enviar os dados
  // do endereço para a API.
  Map<String, dynamic> toJson() {
    return {
      // Nome do usuário.
      //
      // O nome da propriedade precisa ser exatamente
      // o que a API espera receber.
      'nomeUsuario': userName,

      // CEP.
      'cep': zipCode,

      // Logradouro.
      'logradouro': street,

      // Bairro.
      'bairro': neighborhood,

      // Cidade.
      'cidade': city,

      // Estado.
      'uf': state,

      // Tipo do endereço.
      'tipo': type,
    };
  }
}
