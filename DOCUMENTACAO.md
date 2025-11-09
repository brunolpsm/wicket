# 📘 Projeto EAR/WAR – Spring 3.2 + Spring Batch 2.2 + Java 8 + Jetty Embedded

---

## 🧭 Sumário

1. [Visão Geral](#-visão-geral)  
2. [Estrutura de Diretórios](#-estrutura-de-diretórios)  
3. [Módulos do Projeto](#-módulos-do-projeto)  
   - [Módulo `negocio`](#1️⃣-módulo-negocio)  
   - [Módulo `batch`](#2️⃣-módulo-batch)  
   - [Módulo `web`](#3️⃣-módulo-web)  
   - [Módulo `ear`](#4️⃣-módulo-ear)  
4. [Build e Execução](#-build-e-execução)  
5. [Tecnologias Utilizadas](#-tecnologias-utilizadas)  
6. [Diagrama de Dependências](#-diagrama-de-dependências)  
7. [Teste Rápido](#-teste-rápido)  
8. [Licença](#-licença)

---

## 🧩 Visão Geral

Este projeto demonstra uma arquitetura **multi-módulo Maven (EAR/WAR)** utilizando:
- **Spring Framework 3.2.18**
- **Spring Batch 2.2.7**
- **Jetty 9.4 (modo embarcado)**
- **Java 8**
- **Maven 3.x**

> 💡 O objetivo é permitir a execução de jobs *Spring Batch* via interface web (Jetty) ou modo standalone, com empacotamento EAR para deploy corporativo.

---

## 🗂️ Estrutura de Diretórios

```bash
projeto-ear/
├── pom.xml                          # POM pai
├── negocio/
│   ├── pom.xml
│   └── src/main/java/com/empresa/negocio/
│       └── MeuServiceImpl.java
│
├── batch/
│   ├── pom.xml
│   ├── src/main/java/com/empresa/batch/
│   │   ├── Launcher.java
│   │   └── MeuTasklet.java
│   └── src/main/resources/
│       └── batch-context.xml
│
├── web/
│   ├── pom.xml
│   ├── src/main/java/com/empresa/web/
│   │   └── BatchController.java
│   ├── src/main/resources/
│   │   └── batch-context.xml
│   └── src/main/webapp/WEB-INF/
│       ├── web.xml
│       ├── applicationContext.xml
│       └── dispatcher-servlet.xml
│
└── ear/
    ├── pom.xml
    └── src/main/application/META-INF/
        └── application.xml
```

---

## 🧱 Módulos do Projeto

### 1️⃣ Módulo `negocio`
**Finalidade:** camada de lógica de negócio reutilizada por *batch* e *web*.

**Exemplo de classe:**
```java
public class MeuServiceImpl {
    public void fazAlgo() {
        System.out.println("Lógica de negócio executada!");
    }
}
```

---

### 2️⃣ Módulo `batch`
**Finalidade:** processamentos em lote via *Spring Batch*.

**Principais componentes:**
- `batch-context.xml` → configuração Spring Batch.  
- `MeuTasklet.java` → lógica de um *step* batch.  
- `Launcher.java` → executor standalone.

**Execução manual:**
```bash
java -cp batch/target/batch-1.0.0.jar:negocio/target/negocio-1.0.0.jar com.empresa.batch.Launcher
```

---

### 3️⃣ Módulo `web`
**Finalidade:** disponibiliza uma interface HTTP para acionar o *batch*.

**Servidor embutido:** Jetty  
**Inicialização:**
```bash
cd web
mvn jetty:run
```

**Acesso:**  
👉 [http://localhost:8080/app/run-batch](http://localhost:8080/app/run-batch)

**Controlador principal:**
```java
@Controller
public class BatchController {
    @RequestMapping("/run-batch")
    @ResponseBody
    public String runBatch() throws Exception {
        // Executa o job configurado no batch-context.xml
        return "Batch iniciado com sucesso!";
    }
}
```

---

### 4️⃣ Módulo `ear`
**Finalidade:** empacotamento de todos os módulos em um único arquivo **EAR** para deploy corporativo.

**Saída gerada:**
```
ear/target/projeto-ear-1.0.0.ear
```

Pode ser implantado em:
- WildFly / JBoss  
- GlassFish  
- WebLogic

---

## 🏗️ Build e Execução

### 🔹 Criar o projeto via script
```bash
chmod +x setup.sh
./setup.sh
```

### 🔹 Compilar e empacotar tudo
```bash
cd projeto-ear
mvn clean install
```

### 🔹 Executar Jetty (modo web)
```bash
cd web
mvn jetty:run
```
➡ Acesse: [http://localhost:8080/app/run-batch](http://localhost:8080/app/run-batch)

### 🔹 Rodar Batch standalone
```bash
java -cp batch/target/batch-1.0.0.jar:negocio/target/negocio-1.0.0.jar com.empresa.batch.Launcher
```

---

## 🧰 Tecnologias Utilizadas

| Componente              | Versão             | Finalidade                              |
|--------------------------|--------------------|------------------------------------------|
| **Java**                | 8                  | Linguagem base                           |
| **Spring Framework**    | 3.2.18.RELEASE     | Inversão de controle / MVC               |
| **Spring Batch**        | 2.2.7.RELEASE      | Processamento batch                      |
| **Jetty Maven Plugin**  | 9.4.53.v20231009   | Servidor embutido                        |
| **H2 Database**         | 2.1.214            | Banco em memória (testes)                |
| **Maven Compiler Plugin** | 3.11.0           | Compilação do código                     |
| **Maven EAR Plugin**    | 3.3.0              | Empacotamento EAR                        |

---

## 🧩 Diagrama de Dependências

```
[EAR]
 ├── [WEB] ──> [NEGOCIO]
 │        └──> [BATCH]
 ├── [BATCH] ─> [NEGOCIO]
 └── [NEGOCIO]
```

---

## 🧪 Teste Rápido

Após iniciar o Jetty:

```bash
curl http://localhost:8080/app/run-batch
```

**Saída esperada (HTTP):**
```
Batch iniciado com sucesso!
```

**Console:**
```
Lógica de negócio executada!
Batch executado com sucesso!
```

---

## 📄 Licença

Este projeto é um **exemplo educacional** de estrutura Maven multi-módulo com Spring 3.x e Jetty Embedded.  
Pode ser utilizado, modificado e redistribuído livremente para fins de estudo ou projetos internos.
