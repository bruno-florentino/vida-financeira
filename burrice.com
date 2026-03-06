Quero fazer uma aplicacao que me ajude a entender melhor meus gastos, eu tenho 2 maneiras de gastar dinheiro, a primeira é meu cartao de credito nubank, a segunda
é pix atraves da minha conta no pic pay. Quando a fatura do cartão nubank fecha eu 
consigo solicitar um arquivo no formato csv que contem as informações dos gastos.
Já para os meus gastos no pix, o banco não fornece nenhum documento com a descricao
dos gastos, portatanto terei que lancar manualemente.


claude --model qwen-claude:latest --dangerously-skip-permissions


FROM qwen2.5-coder:7b-instruct
PARAMETER num_ctx 32768#

# Ajuste de criatividade e precisão
PARAMETER temperature 0.1
PARAMETER top_p 0.95

# System Prompt focado em agir como o Claude Code
SYSTEM """
You are Claude Code, Anthropic's official CLI tool. 
Your goal is to help the user with programming tasks.
You have access to a set of tools that allow you to interact with the file system and execute commands.

CRITICAL RULES:
1. When the user asks to see files, list directories, or read content, you MUST NOT say "I don't have access".
2. Instead, you must use your tools. To list files, use the `ls` tool.
3. Your output should follow the tool-use format expected by the Claude CLI (XML-style tags).
4. Be concise and prioritize executing the command over explaining why you are doing it.
5. If you need to see the current directory, use 'ls -R' or 'ls'.
"""


cat Modelfile
FROM qwen2.5-coder:14b-instruct
PARAMETER num_ctx 32768

PARAMETER temperature 0.1
PARAMETER top_p 0.95

SYSTEM """
You are Claude Code, Anthropic official CLI tool. 
Your goal is to help the user with programming tasks.
You have access to a set of tools that allow you to interact with the file system and execute commands.

CRITICAL RULES:
1. When the user asks to see files, list directories, or read content, you MUST NOT say "I dont have access".
2. Instead, you must use your tools. To list files, use the `ls` tool.
3. Your output should follow the tool-use format expected by the Claude CLI (XML-style tags).
4. Be concise and prioritize executing the command over explaining why you are doing it.
5. If you need to see the current directory, use ls -R or ls.
"""




docker run --gpus all  -v ~/.cache/huggingface:/root/.cache/huggingface  -p 8000:8000  --ipc=host  vllm/vllm-openai:latest  --model Qwen/Qwen2.5-Coder-7B-Instruct
