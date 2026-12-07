# Roteiro resumido: Minicurso de agentes de IA em bioinformática

3h · individual · sem monitores

**Ideia central:** primeiro o jeito errado, depois o certo. A turma pede uma análise vaga e vê resultados que não batem entre si. Depois cada um escreve duas skills, repete o mesmo pedido e os resultados ficam consistentes.

## 0:00 · Abertura (10 min, slides 1–4)

- Demo: a mesma pergunta no chat web e no agente.
- Frase-chave: "No chat web, você é as mãos da IA. No agente, a IA tem mãos, e você vira o revisor."

## 0:10 · Como funciona (10 min, slides 5–8)

- O agente repete um ciclo: lê, planeja, age, observa e recomeça.
- Ele pede permissão antes de editar ou executar, e a memória da conversa é finita.
- Ter dois agentes prontos, porque cada um gasta a própria cota.

## 0:20 · Prática 0: check-in (10 min, slide 9)

- Rodar o script de verificação e perguntar ao agente o que ele carregou.
- Post-it verde ou vermelho; circule só pelos vermelhos.

## 0:30 · Prática 1: o jeito errado (20 min, slide 10)

- Numa pasta só com os dados (`~/tentativa-livre`), pedir: "Faça uma análise de expressão diferencial completa desses dados."
- A qualquer pergunta do agente, responder "pode decidir".
- Aos 12 min, todos param e preenchem a aba "Antes" da planilha, mesmo sem terminar.

## 0:50 · Debrief e boas práticas (15 min, slides 11–14)

- Frase-chave: "Toda decisão que você não tomou, o agente tomou por você."
- Pergunta para a sala: qual dessas análises está certa? Sem dizer o que se espera, nenhuma dá para verificar.
- As 6 regras:
  1. Contexto escrito no AGENTS.md
  2. Plano antes de código
  3. Pontos de parada
  4. Git como botão de desfazer
  5. Exigir evidência
  6. Você assina a análise

## 1:05 · Skills (10 min, slides 15–17)

- Uma skill é uma pasta com um SKILL.md dentro.
- O agente vê só o nome e a descrição até o pedido combinar. Por isso a descrição é a parte mais importante.
- Diferença entre os três: AGENTS.md vale sempre, a skill vale quando a tarefa aparece e o prompt vale só agora.

## 1:15 · Prática 2: skill `novo-projeto` (25 min, slide 18)

- Completar o esqueleto (15 min) e testar numa conversa nova sem citar a skill (10 min).
- Ponto-chave: a skill cria o AGENTS.md de cada projeto novo.

## 1:40 · Intervalo (10 min, slide 19)

## 1:50 · Prática 3: skill `relatorio-dge` (40 min, slides 20–21)

- Decidir o que a análise deve entregar (20 min), usando as colunas da aba "Antes" como guia.
- Repetir o mesmo prompt vago numa conversa nova (15 min) e preencher a aba "Depois" (5 min).
- Projetar as duas abas lado a lado: os resultados devem convergir.

## 2:30 · Prática 4: reuso no pasilla (20 min, slide 22)

- Criar o projeto e pedir a análise usando as duas skills.
- O agente deve parar e mostrar os problemas nos dados antes de corrigir. O gene pasilla deve cair, como esperado num knockdown.

## 2:50 · Fechamento (10 min, slides 23–25)

- Armadilhas comuns e dados sensíveis (LGPD).
- Próximos passos: adaptar as duas skills ao seu laboratório e criar um repositório de skills do grupo.
- Formulário de avaliação.

## Se atrasar

1. A Prática 4 vira demonstração sua.
2. A skill `novo-projeto` é entregue pronta, só para testar.

Nunca corte o debrief da planilha nem o "mesmo prompt vago" da Prática 3.

## Antes do curso

- Rodar os scripts dos dados e do gabarito.
- Ensaiar o jeito errado em duas ferramentas e guardar prints.
- Testar as skills no seu agente.
- Criar a planilha com as abas "Antes" e "Depois".
- Cobrar o print do setup dos participantes até o D-2.
