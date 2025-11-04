mixin ProductValidator {
  // Valida a lista de imagens.
  // A lista pode ser nula ou vazia. O tipo é List? porque o FormField passa um valor anulável.
  String? validateImages(List? images) {
    if (images == null || images.isEmpty) {
      return "Adicione imagens ao produto";
    }
    return null;
  }

  // Valida o título do produto.
  // O texto pode ser nulo ou vazio.
  String? validateTitle(String? text) {
    if (text == null || text.isEmpty) {
      return "Preencha o título do produto";
    }
    return null;
  }

  // Valida a descrição do produto.
  String? validateDescription(String? text) {
    if (text == null || text.isEmpty) {
      return "Preencha a descrição do produto";
    }
    return null;
  }

  // Valida o preço do produto.
  String? validatePrice(String? text) {
    if (text == null || text.isEmpty) {
      return "Preencha o preço";
    }

    // Verifica se o formato do preço é válido (com até 2 casas decimais).
    // Aceita tanto ponto quanto vírgula como separador.
    final priceRegExp = RegExp(r'^\d*([.,]\d{2,2})?$');
    if (!priceRegExp.hasMatch(text)) {
      return "Preço inválido (máx. 2 casas decimais)";
    }

    // Tenta converter o texto para um número.
    // Substitui a vírgula por ponto para aceitar ambos os formatos.
    double? price = double.tryParse(text.replaceAll(",", "."));

    // Esta verificação é uma segurança extra, embora a RegExp já cubra a maioria dos casos.
    if (price == null) {
      return "Preço inválido";
    }

    if (price <= 0) {
      return "O preço deve ser maior que zero";
    }

    return null;
  }
}
