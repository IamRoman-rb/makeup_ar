# Política de privacidade (RASCUNHO)

Vigência: {{effectiveDate}}. Este texto é um rascunho técnico que descreve o que o app faz. Não é assessoria jurídica e deve ser revisado por um advogado antes da publicação. Prevalece a versão em espanhol. [REVISAR: idioma prevalente.]

## Responsável

{{controllerName}}, CUIT {{controllerTaxId}}, com endereço em {{controllerAddress}}. Contato para assuntos de dados pessoais: {{privacyEmail}}.

## Onde seus dados ficam guardados

Sua conta e seu perfil ficam guardados no nosso servidor, para você poder entrar de outro telefone, e uma cópia fica neste telefone para usar o app sem conexão. Sua foto de perfil, seus looks salvos e "Meus looks" ficam guardados só neste telefone, no armazenamento privado do app. [COMPLETAR: provedor e país do servidor.]

## Quais dados usamos e para quê

- Conta: e-mail, nome, data de nascimento, DNI (documento) e uma senha. O nosso servidor guarda a senha de forma transformada (hash), nunca em texto claro; o telefone guarda só uma credencial de sessão (que expira e se renova) no armazenamento seguro do sistema (Keystore ou Keychain). Servem para abrir sua conta, calcular sua idade (com a data) e evitar contas repetidas (com o DNI). O DNI não pode ser alterado depois do cadastro.
- Perfil (opcional): tipo e tom de pele e preferências de maquiagem. Servem para personalizar o app. [REVISAR: se o tom de pele pode ser considerado dado sensível segundo o art. 2 da Lei 25.326 e qual consentimento exige.]
- Foto de perfil (opcional): você a escolhe na galeria. Guardamos uma cópia reduzida e sem metadados (localização, câmera, data) na pasta do app.
- Câmera ao vivo: a imagem é processada no telefone para localizar pontos do rosto (olhos, lábios, contorno) e desenhar a maquiagem virtual. Nenhuma foto ou vídeo é gravado, nada é enviado e a imagem não é usada para reconhecer quem você é: não são criados modelos para identificar pessoas.
- Guia de maquiagem: mede cores e posições do seu rosto no telefone durante a sessão. Nenhuma imagem é guardada.
- Fotos de referência e de produto (Studio): analisadas no telefone; ficam só números (cores e intensidades). A foto não é guardada nem enviada. Use fotos suas ou com permissão da pessoa que aparece.
- Looks salvos e "Meus looks": as receitas de maquiagem que você salva.
- DNI: ao se cadastrar, o app envia seu DNI ao nosso servidor só para verificar que ele não esteja em outra conta. O servidor não guarda o número: guarda uma impressão (HMAC com uma chave secreta do servidor) junto da sua conta. Ao excluir sua conta, essa impressão é apagada. [REVISAR: DNI como dado pessoal (Lei 25.326), base legal, finalidade e prazo de conservação.]
- Guia com IA (VIP): quando você pergunta algo ao guia, enviamos ao nosso servidor o texto da sua pergunta, o identificador aleatório da sua conta (para verificar o VIP e contar sua cota), o nome e os passos do look e o que o guia mediu naquele momento (por exemplo, "falta cor nos lábios"). Nunca enviamos imagens da câmera nem do seu rosto. Nosso servidor não guarda seus textos nem as respostas: só quantas vezes você usou a IA na semana e no dia, para os limites. Não escreva dados pessoais nas suas perguntas.
- Perguntas por voz (opcional, Android): se você tocar no microfone no guia, o app pede permissão para usá-lo. O que você diz vira texto pelo reconhecimento de voz do celular (dependendo do celular, pode ser feito pelo próprio celular ou pelos servidores do Google). O app não grava nem guarda áudio: só usa o texto, como se você tivesse escrito.

## Terceiros que recebem dados

- VIP: o app não processa pagamentos nem vê dados de cartão. Para saber se você tem VIP, o app pergunta ao nosso servidor com o identificador da sua conta.
- IA: as perguntas ao guia são processadas pela Anthropic, PBC (Claude), por meio do nosso servidor. A Anthropic recebe o texto e o contexto descritos acima, nunca imagens nem seu email ou nome. [REVISAR: Anthropic como operador, transferência internacional (art. 12 Lei 25.326), prazos de retenção da Anthropic e contrato.] Nosso servidor fica em [COMPLETAR: provedor e país do servidor].
- Fontes: o app baixa suas fontes dos servidores do Google Fonts na primeira vez que as usa. O Google recebe o endereço IP e dados técnicos da solicitação.
- Imagens do catálogo: as capas dos filtros vêm dentro do app e não são baixadas da internet. Se um look tem uma imagem hospedada na internet, o servidor que a hospeda recebe seu endereço IP ao exibi-la.
- Backup do sistema: se o backup do Android ou do iCloud estiver ativado, o sistema operacional pode incluir os dados do app no seu backup, na sua conta Google ou Apple.

Não vendemos seus dados nem os usamos para publicidade. O app não inclui ferramentas de análise nem de publicidade.

## Consentimento

Ao criar a conta você aceita esta política. Você pode retirar seu consentimento a qualquer momento excluindo sua conta. [REVISAR: forma do consentimento segundo os arts. 5 e 6 da Lei 25.326.]

## Por quanto tempo são guardados

- No telefone: enquanto sua conta existir. Ao excluir a conta, são apagados seu perfil, sua foto, seus looks salvos e "Meus looks". Se você desinstalar o app, o sistema apaga os dados dele.
- No nosso servidor: sua conta e seu perfil, enquanto a conta existir; ao excluí-la, eles são apagados (também a impressão do DNI). Além disso, quantas vezes você usou a IA por semana e por dia, para aplicar os limites. [COMPLETAR: prazo de exclusão desses contadores e dos registros técnicos do servidor.]

## Seus direitos

Você pode acessar, retificar, atualizar e pedir a exclusão dos seus dados (arts. 14, 15 e 16 da Lei 25.326):

- No app: Perfil > Privacidade e dados (ver e copiar seus dados), Editar perfil (corrigir) e Configurações da conta > Excluir conta (apagar).
- Por e-mail para {{privacyEmail}}.

O titular dos dados pessoais tem a faculdade de exercer o direito de acesso a eles gratuitamente em intervalos não inferiores a seis meses, salvo se for comprovado um interesse legítimo, conforme o artigo 14, inciso 3 da Lei N° 25.326. A Agência de Acesso à Informação Pública, como Órgão de Controle da Lei N° 25.326, tem a atribuição de atender às denúncias e reclamações de quem for afetado em seus direitos pelo descumprimento das normas de proteção de dados pessoais. [REVISAR: texto vigente da legenda exigida pela AAIP e inscrição da base de dados.]

## Menores de idade

Para criar uma conta é preciso ter pelo menos {{minimumAge}} anos. [REVISAR: idade mínima, consentimento de pais ou responsáveis (art. 26 do Código Civil e Comercial) e Lei 26.061.]

A idade é calculada pela data de nascimento que você informa.

## Segurança

Os dados ficam no armazenamento privado do app, ao qual outros apps não têm acesso. A senha é guardada com hash e sal. O banco de dados do telefone é criptografado (ChaCha20-Poly1305) com uma chave guardada pelo sistema (Android Keystore ou Keychain do iOS) que não sai do telefone: uma cópia do arquivo não pode ser lida. Quem estiver com seu telefone desbloqueado e o app aberto ainda poderia ver seus dados. Use um bloqueio de tela.

## Alterações

Se mudarmos esta política, publicaremos a nova versão com sua data de vigência. [REVISAR: como se avisa e se é preciso pedir a aceitação de novo; hoje o app não guarda qual versão você aceitou.]

## Contato

{{controllerName}} · {{privacyEmail}} · Suporte: {{supportContact}}
