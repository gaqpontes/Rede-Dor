# Rede Dor

**Equipe do projeto:** Autor do projeto

## Descrição do projeto

O projeto Rede Dor é um sistema para organizar os cadastros de pacientes e funcionários, os atendimentos, as fichas de anamnese e as receitas. Ele reunirá as informações que hoje são anotadas em cadernos separados, para evitar registros repetidos e facilitar a consulta dos dados.

O sistema permitirá cadastrar e atualizar pessoas, consultar pacientes pelo CPF, registrar funcionários e abrir atendimentos. Também será possível identificar os profissionais que participaram de cada atendimento, preencher a anamnese e registrar receitas em texto livre. A anamnese reúne a queixa do paciente, seu histórico médico e as observações do profissional.

## Entidades e dados registrados

- **Pessoa:** CPF, nome completo, data de nascimento, endereço e telefones de contato. O endereço será dividido em logradouro, número, bairro e CEP. A pessoa poderá ter mais de um telefone, e a idade será calculada pela data de nascimento.
- **Paciente:** Vínculo com o cadastro da pessoa, identificado pelo CPF. Não haverá dados adicionais além do cadastro base.
- **Funcionário:** Matrícula única, vínculo com a pessoa pelo CPF e indicação dos grupos aos quais pertence: equipe médica, grupo administrativo ou ambos.
- **Equipe médica:** Vínculo com o funcionário e função exercida: médico, enfermeiro ou técnico em enfermagem.
- **Médico:** Vínculo com o funcionário e CRM.
- **Enfermeiro:** Vínculo com o funcionário e COREN.
- **Técnico em enfermagem:** Vínculo com o funcionário e identificação da função.
- **Funcionário administrativo:** Vínculo com o funcionário e função exercida, como administração, segurança, almoxarifado ou gestão.
- **Atendimento:** Código de identificação, data, hora e paciente atendido. Os profissionais responsáveis ficarão vinculados ao atendimento pelo registro de participação.
- **Participação no atendimento:** Atendimento, funcionário da equipe médica e papel desempenhado, como avaliação, triagem ou auxílio em procedimentos.
- **Ficha de anamnese:** Atendimento ao qual pertence, queixa principal, histórico médico e observações do profissional.
- **Receita:** Código de identificação, data de emissão, conteúdo em texto livre, atendimento e médico responsável pela emissão.

## Regras de funcionamento

- Cada CPF terá um único cadastro. Uma pessoa poderá ser paciente, funcionária ou exercer os dois papéis ao mesmo tempo. Todo funcionário deverá pertencer à equipe médica, ao grupo administrativo ou aos dois grupos.
- Um paciente poderá ter vários atendimentos, mas cada atendimento pertencerá a um único paciente. Todo atendimento deverá ter pelo menos um profissional responsável da equipe médica. Um profissional poderá participar de vários atendimentos, com seu papel registrado em cada um.
- Cada atendimento terá sua própria ficha de anamnese, que não será compartilhada com outro atendimento.
- Um atendimento poderá não gerar receitas ou gerar uma ou mais receitas. Cada receita pertencerá a um único atendimento e será emitida por um médico que participa dele. O conteúdo da receita será registrado em texto livre.

## Atores e capacidades

- **Recepcionista**
  - Cadastrar e atualizar os dados dos pacientes e buscar pacientes pelo CPF para evitar cadastros repetidos.
  - Abrir atendimentos e vincular o paciente e os profissionais responsáveis.
- **Funcionário administrativo**
  - Cadastrar e atualizar funcionários, matrículas, grupos, funções e registros profissionais.
- **Médico**
  - Consultar os dados do paciente e seus atendimentos, preencher a anamnese e registrar sua participação.
  - Emitir receitas em texto livre e consultar as receitas dos atendimentos em que participa.
- **Enfermeiro**
  - Consultar os dados do paciente, registrar sua participação na triagem e preencher as informações da anamnese relacionadas à triagem.
- **Técnico em enfermagem**
  - Consultar os dados necessários ao atendimento e registrar sua participação no auxílio aos procedimentos.
