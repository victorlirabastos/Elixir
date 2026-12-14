
# Define o módulo responsável pelas operações com contatos.
defmodule AgendaCli.Contacts do

  # Documentação oficial do módulo.
  # Pode ser consultada pelas ferramentas de documentação do Elixir.
  @moduledoc """
  Operações funcionais sobre a lista de contatos.
  """

  # Atributo do módulo que define os campos permitidos na busca.
  # A notação :name representa um atom em Elixir.
  @search_fields [:name, :phone, :email]

  # Define quais campos podem ser adicionados ou editados.
  # O :id fica de fora porque não deve ser alterado manualmente.
  @editable_fields [:name, :company, :phone, :email]


  # ==========================================================
  # FUNÇÃO ADD — ADICIONAR CONTATO
  # ==========================================================

  # Recebe a lista atual de contatos e um mapa com os atributos
  # do novo contato.
  def add(contacts, attributes) do

    # Obtém o horário atual em milissegundos desde a época Unix.
    # Esse timestamp será usado como base para gerar um ID.
    timestamp = System.system_time(:millisecond)

    # Calcula um ID que não esteja em uso na lista.
    id =

      # Inicia o processamento com a lista de contatos.
      contacts

      # Extrai o ID de cada contato e produz uma lista de IDs.
      # & &1.id é uma função anônima abreviada.
      |> Enum.map(& &1.id)

      # Percorre os IDs existentes e acumula um candidato.
      # O acumulador começa com o timestamp atual.
      |> Enum.reduce(timestamp, fn existing_id, candidate ->

        # Se o ID existente for maior ou igual ao candidato,
        # usamos o próximo inteiro para evitar a colisão.
        if existing_id >= candidate do
          existing_id + 1

        # Caso contrário, mantemos o candidato atual.
        else
          candidate
        end
      end)

    # Constrói o mapa que representa o novo contato.
    contact =

      # Recebe o mapa com os atributos informados.
      attributes

      # Mantém apenas name, company, phone e email.
      # Outros campos são descartados.
      |> Map.take(@editable_fields)

      # Adiciona a chave :id com o valor gerado anteriormente.
      |> Map.put(:id, id)

    # Insere o contato no início da lista.
    # O operador | separa a cabeça da lista de sua cauda.
    # Retorna uma NOVA lista, preservando a original.
    [contact | contacts]
  end


  # ==========================================================
  # FUNÇÃO DELETE — REMOVER CONTATO
  # ==========================================================

  # Recebe a lista e o ID do contato que será removido.
  def delete(contacts, id) do

    # Procura o contato pelo ID e analisa o resultado.
    case get(contacts, id) do

      # Se get/2 retornar nil, o contato não existe.
      nil ->

        # Retorna uma tupla informando o erro.
        {:error, :not_found}

      # Corresponde a qualquer contato encontrado.
      # O prefixo _ indica que não utilizaremos esse valor.
      _contact ->

        # Constrói uma nova lista sem o contato removido.
        updated =

          # Percorre a lista original.
          Enum.reject(contacts, fn contact ->

            # Retorna true para o contato que deve ser removido.
            # == compara os valores dos IDs.
            contact.id == id
          end)

        # Retorna uma tupla de sucesso e a lista atualizada.
        {:ok, updated}
    end
  end


  # ==========================================================
  # FUNÇÃO EDIT — EDITAR CONTATO
  # ==========================================================

  # Recebe a lista, o ID e um mapa com os campos a alterar.
  def edit(contacts, id, attributes) do

    # Verifica se o contato existe.
    case get(contacts, id) do

      # Se não foi encontrado, retorna um erro.
      nil ->
        {:error, :not_found}

      # Se foi encontrado, executa a atualização.
      _contact ->

        # Filtra apenas os campos cuja edição é permitida.
        # O ID não pode ser alterado por essa operação.
        allowed_attributes = Map.take(attributes, @editable_fields)

        # Cria a nova lista de contatos.
        updated =

          # Enum.map percorre todos os contatos e retorna
          # uma lista com os resultados da função anônima.
          Enum.map(contacts, fn contact ->

            # Verifica se o contato atual possui o ID procurado.
            if contact.id == id do

              # Combina os mapas.
              # Campos presentes em allowed_attributes
              # substituem os valores antigos.
              Map.merge(contact, allowed_attributes)

            # Para os demais contatos, não fazemos alterações.
            else
              contact
            end
          end)

        # Retorna a nova lista dentro de uma tupla de sucesso.
        {:ok, updated}
    end
  end


  # ==========================================================
  # FUNÇÃO SEARCH — PESQUISAR CONTATOS
  # ==========================================================

  # Recebe a lista, o campo de pesquisa e o texto procurado.
  # A guarda when exige:
  # 1. Que o campo esteja entre os permitidos.
  # 2. Que o valor pesquisado seja uma string.
  def search(contacts, field, value)
      when field in @search_fields and is_binary(value) do

    # Converte a pesquisa para letras minúsculas.
    # Isso permite ignorar diferenças entre maiúsculas e minúsculas.
    term = String.downcase(value)

    # Inicia o pipeline com a lista de contatos.
    contacts

    # Mantém apenas os contatos que satisfazem a condição.
    |> Enum.filter(fn contact ->

      # Recebe o mapa correspondente a cada contato.
      contact

      # Obtém o valor do campo indicado.
      # Caso a chave não exista, utiliza uma string vazia.
      |> Map.get(field, "")

      # Converte o conteúdo do campo para minúsculas.
      |> String.downcase()

      # Verifica se o campo contém o texto pesquisado.
      # Retorna true ou false para Enum.filter.
      |> String.contains?(term)
    end)
  end


  # Segunda cláusula da função search/3.
  # É executada quando os argumentos não atendem à guarda
  # da primeira cláusula.
  # Os argumentos começam com _ porque não são utilizados.
  def search(_contacts, _field, _value), do: []


  # ==========================================================
  # FUNÇÃO GET — LOCALIZAR CONTATO PELO ID
  # ==========================================================

  # Recebe a lista de contatos e o ID desejado.
  def get(contacts, id) do

    # Enum.find retorna o primeiro elemento que satisfaz
    # a condição, ou nil quando não encontra nenhum.
    Enum.find(contacts, fn contact ->

      # Compara o ID do contato atual com o ID informado.
      contact.id == id
    end)
  end


  # ==========================================================
  # FUNÇÃO LIST — LISTAR CONTATOS
  # ==========================================================

  # Retorna a lista recebida sem transformações.
  # A sintaxe de uma linha é útil para funções simples.
  def list(contacts), do: contacts

end
