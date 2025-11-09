#!/bin/bash

# =============================================================================
# Projeto EAR/WAR com Spring 3.2.18 + Spring Batch 2.2.7 + Java 8
#   • Jetty Embedded (mvn jetty:run)
#   • Batch executável via web (http://localhost:8080/app/run-batch)
#   • Batch standalone (java -cp … Launcher)
#   • EAR gerado (projeto-ear-1.0.0.ear)
# =============================================================================

ROOT_DIR="projeto-ear"
mkdir -p "$ROOT_DIR"
cd "$ROOT_DIR" || exit 1

echo "Criando projeto em $ROOT_DIR..."

# ----------------------------------------------------------------------
# 1. POM pai (projeto-ear-parent)
# ----------------------------------------------------------------------
cat <<'EOF' > pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.empresa</groupId>
    <artifactId>projeto-ear-parent</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <name>Projeto EAR/WAR – Java 8 + Spring 3.2 + Jetty Embedded</name>

    <properties>
        <java.version>1.8</java.version>
        <spring.version>3.2.18.RELEASE</spring.version>
        <spring.batch.version>2.2.7.RELEASE</spring.batch.version>
        <maven.compiler.source>${java.version}</maven.compiler.source>
        <maven.compiler.target>${java.version}</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <modules>
        <module>negocio</module>
        <module>web</module>
        <module>batch</module>
        <module>ear</module>
    </modules>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework</groupId>
                <artifactId>spring-context</artifactId>
                <version>${spring.version}</version>
            </dependency>
            <dependency>
                <groupId>org.springframework</groupId>
                <artifactId>spring-webmvc</artifactId>
                <version>${spring.version}</version>
            </dependency>
            <dependency>
                <groupId>org.springframework.batch</groupId>
                <artifactId>spring-batch-core</artifactId>
                <version>${spring.batch.version}</version>
            </dependency>
            <dependency>
                <groupId>org.springframework</groupId>
                <artifactId>spring-jdbc</artifactId>
                <version>${spring.version}</version>
            </dependency>
        </dependencies>
    </dependencyManagement>

    <build>
        <pluginManagement>
            <plugins>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-compiler-plugin</artifactId>
                    <version>3.11.0</version>
                    <configuration>
                        <source>${java.version}</source>
                        <target>${java.version}</target>
                    </configuration>
                </plugin>
            </plugins>
        </pluginManagement>
    </build>
</project>
EOF

# ----------------------------------------------------------------------
# 2. Módulo negocio
# ----------------------------------------------------------------------
mkdir -p negocio/src/main/java/com/empresa/negocio

cat <<'EOF' > negocio/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>com.empresa</groupId>
        <artifactId>projeto-ear-parent</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>negocio</artifactId>
    <packaging>jar</packaging>

    <dependencies>
        <dependency>
            <groupId>org.springframework</groupId>
            <artifactId>spring-context</artifactId>
        </dependency>
    </dependencies>
</project>
EOF

cat <<'EOF' > negocio/src/main/java/com/empresa/negocio/MeuServiceImpl.java
package com.empresa.negocio;

public class MeuServiceImpl {
    public void fazAlgo() {
        System.out.println("Lógica de negócio executada!");
    }
}
EOF

# ----------------------------------------------------------------------
# 3. Módulo web (com Jetty)
# ----------------------------------------------------------------------
mkdir -p web/src/main/java/com/empresa/web
mkdir -p web/src/main/webapp/WEB-INF
mkdir -p web/src/main/resources

cat <<'EOF' > web/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>com.empresa</groupId>
        <artifactId>projeto-ear-parent</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>web</artifactId>
    <packaging>war</packaging>

    <dependencies>
        <dependency>
            <groupId>com.empresa</groupId>
            <artifactId>negocio</artifactId>
            <version>1.0.0</version>
        </dependency>
        <dependency>
            <groupId>com.empresa</groupId>
            <artifactId>batch</artifactId>
            <version>1.0.0</version>
        </dependency>
        <dependency>
            <groupId>org.springframework</groupId>
            <artifactId>spring-webmvc</artifactId>
        </dependency>
        <dependency>
            <groupId>javax.servlet</groupId>
            <artifactId>javax.servlet-api</artifactId>
            <version>3.1.0</version>
            <scope>provided</scope>
        </dependency>
        <dependency>
            <groupId>javax.servlet</groupId>
            <artifactId>jstl</artifactId>
            <version>1.2</version>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <!-- Jetty Embedded -->
            <plugin>
                <groupId>org.eclipse.jetty</groupId>
                <artifactId>jetty-maven-plugin</artifactId>
                <version>9.4.53.v20231009</version>
                <configuration>
                    <webApp>
                        <contextPath>/app</contextPath>
                    </webApp>
                    <httpConnector>
                        <port>8080</port>
                    </httpConnector>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
EOF

# web.xml
cat <<'EOF' > web/src/main/webapp/WEB-INF/web.xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app xmlns="http://java.sun.com/xml/ns/javaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://java.sun.com/xml/ns/javaee
                             http://java.sun.com/xml/ns/javaee/web-app_3_0.xsd"
         version="3.0">

    <display-name>Web Module</display-name>

    <context-param>
        <param-name>contextConfigLocation</param-name>
        <param-value>/WEB-INF/applicationContext.xml</param-value>
    </context-param>

    <listener>
        <listener-class>org.springframework.web.context.ContextLoaderListener</listener-class>
    </listener>

    <servlet>
        <servlet-name>dispatcher</servlet-name>
        <servlet-class>org.springframework.web.servlet.DispatcherServlet</servlet-class>
        <init-param>
            <param-name>contextConfigLocation</param-name>
            <param-value>/WEB-INF/dispatcher-servlet.xml</param-value>
        </init-param>
        <load-on-startup>1</load-on-startup>
    </servlet>

    <servlet-mapping>
        <servlet-name>dispatcher</servlet-name>
        <url-pattern>/</url-pattern>
    </servlet-mapping>
</web-app>
EOF

# applicationContext.xml
cat <<'EOF' > web/src/main/webapp/WEB-INF/applicationContext.xml
<?xml version="1.0" encoding="UTF-8"?>
<beans xmlns="http://www.springframework.org/schema/beans"
       xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
       xmlns:context="http://www.springframework.org/schema/context"
       xsi:schemaLocation="
           http://www.springframework.org/schema/beans
           http://www.springframework.org/schema/beans/spring-beans-3.2.xsd
           http://www.springframework.org/schema/context
           http://www.springframework.org/schema/context/spring-context-3.2.xsd">

    <context:component-scan base-package="com.empresa.web, com.empresa.negocio, com.empresa.batch" />

    <import resource="classpath:batch-context.xml" />
</beans>
EOF

# dispatcher-servlet.xml
cat <<'EOF' > web/src/main/webapp/WEB-INF/dispatcher-servlet.xml
<?xml version="1.0" encoding="UTF-8"?>
<beans xmlns="http://www.springframework.org/schema/beans"
       xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
       xmlns:mvc="http://www.springframework.org/schema/mvc"
       xmlns:context="http://www.springframework.org/schema/context"
       xsi:schemaLocation="
           http://www.springframework.org/schema/beans
           http://www.springframework.org/schema/beans/spring-beans-3.2.xsd
           http://www.springframework.org/schema/mvc
           http://www.springframework.org/schema/mvc/spring-mvc-3.2.xsd
           http://www.springframework.org/schema/context
           http://www.springframework.org/schema/context/spring-context-3.2.xsd">

    <mvc:annotation-driven />
    <context:component-scan base-package="com.empresa.web" />
</beans>
EOF

# BatchController corrigido
cat <<'EOF' > web/src/main/java/com/empresa/web/BatchController.java
package com.empresa.web;

import org.springframework.batch.core.Job;
import org.springframework.batch.core.JobParameters;
import org.springframework.batch.core.JobParametersBuilder;
import org.springframework.batch.core.launch.JobLauncher;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

@Controller
public class BatchController {

    @Autowired private JobLauncher jobLauncher;
    @Autowired private Job meuJob;

    @RequestMapping("/run-batch")
    @ResponseBody
    public String runBatch() throws Exception {
        JobParameters params = new JobParametersBuilder()
                .addLong("time", System.currentTimeMillis())
                .toJobParameters();

        jobLauncher.run(meuJob, params);
        return "Batch iniciado com sucesso!";
    }
}
EOF

# ----------------------------------------------------------------------
# 4. Módulo batch
# ----------------------------------------------------------------------
mkdir -p batch/src/main/java/com/empresa/batch
mkdir -p batch/src/main/resources

cat <<'EOF' > batch/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>com.empresa</groupId>
        <artifactId>projeto-ear-parent</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>batch</artifactId>
    <packaging>jar</packaging>

    <dependencies>
        <dependency>
            <groupId>com.empresa</groupId>
            <artifactId>negocio</artifactId>
            <version>1.0.0</version>
        </dependency>
        <dependency>
            <groupId>org.springframework</groupId>
            <artifactId>spring-context</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.batch</groupId>
            <artifactId>spring-batch-core</artifactId>
        </dependency>
        <dependency>
            <groupId>com.h2database</groupId>
            <artifactId>h2</artifactId>
            <version>2.1.214</version>
        </dependency>
    </dependencies>
</project>
EOF

# batch-context.xml
cat <<'EOF' > batch/src/main/resources/batch-context.xml
<?xml version="1.0" encoding="UTF-8"?>
<beans xmlns="http://www.springframework.org/schema/beans"
       xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
       xmlns:batch="http://www.springframework.org/schema/batch"
       xsi:schemaLocation="
           http://www.springframework.org/schema/beans
           http://www.springframework.org/schema/beans/spring-beans-3.2.xsd
           http://www.springframework.org/schema/batch
           http://www.springframework.org/schema/batch/spring-batch-2.2.xsd">

    <bean id="jobRepository" class="org.springframework.batch.core.repository.support.MapJobRepositoryFactoryBean">
        <property name="transactionManager" ref="transactionManager"/>
    </bean>

    <bean id="transactionManager" class="org.springframework.batch.support.transaction.ResourcelessTransactionManager"/>

    <bean id="jobLauncher" class="org.springframework.batch.core.launch.support.SimpleJobLauncher">
        <property name="jobRepository" ref="jobRepository"/>
    </bean>

    <batch:job id="meuJob">
        <batch:step id="step1">
            <batch:tasklet ref="meuTasklet"/>
        </batch:step>
    </batch:job>

    <bean id="meuTasklet" class="com.empresa.batch.MeuTasklet">
        <property name="meuService" ref="meuService"/>
    </bean>

    <bean id="meuService" class="com.empresa.negocio.MeuServiceImpl"/>
</beans>
EOF

# Launcher
cat <<'EOF' > batch/src/main/java/com/empresa/batch/Launcher.java
package com.empresa.batch;

import org.springframework.batch.core.Job;
import org.springframework.batch.core.JobParameters;
import org.springframework.batch.core.JobParametersBuilder;
import org.springframework.batch.core.launch.JobLauncher;
import org.springframework.context.ApplicationContext;
import org.springframework.context.support.ClassPathXmlApplicationContext;

public class Launcher {
    public static void main(String[] args) {
        ApplicationContext ctx = new ClassPathXmlApplicationContext("classpath:batch-context.xml");
        JobLauncher launcher = ctx.getBean(JobLauncher.class);
        Job job = ctx.getBean("meuJob", Job.class);
        try {
            JobParameters params = new JobParametersBuilder()
                    .addLong("time", System.currentTimeMillis())
                    .toJobParameters();
            launcher.run(job, params);
            System.out.println("Batch executado com sucesso!");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
EOF

# MeuTasklet
cat <<'EOF' > batch/src/main/java/com/empresa/batch/MeuTasklet.java
package com.empresa.batch;

import org.springframework.batch.core.StepContribution;
import org.springframework.batch.core.scope.context.ChunkContext;
import org.springframework.batch.core.step.tasklet.Tasklet;
import org.springframework.batch.repeat.RepeatStatus;
import com.empresa.negocio.MeuServiceImpl;

public class MeuTasklet implements Tasklet {
    private MeuServiceImpl meuService;

    public void setMeuService(MeuServiceImpl meuService) {
        this.meuService = meuService;
    }

    @Override
    public RepeatStatus execute(StepContribution contribution, ChunkContext chunkContext) throws Exception {
        meuService.fazAlgo();
        return RepeatStatus.FINISHED;
    }
}
EOF

# ----------------------------------------------------------------------
# 5. Módulo ear
# ----------------------------------------------------------------------
mkdir -p ear/src/main/application/META-INF

cat <<'EOF' > ear/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>com.empresa</groupId>
        <artifactId>projeto-ear-parent</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>projeto-ear</artifactId>
    <packaging>ear</packaging>

    <dependencies>
        <dependency>
            <groupId>com.empresa</groupId>
            <artifactId>web</artifactId>
            <version>1.0.0</version>
            <type>war</type>
        </dependency>
        <dependency>
            <groupId>com.empresa</groupId>
            <artifactId>negocio</artifactId>
            <version>1.0.0</version>
        </dependency>
        <dependency>
            <groupId>com.empresa</groupId>
            <artifactId>batch</artifactId>
            <version>1.0.0</version>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-ear-plugin</artifactId>
                <version>3.3.0</version>
                <configuration>
                    <version>7</version>
                    <defaultLibBundleDir>lib/</defaultLibBundleDir>
                    <modules>
                        <webModule>
                            <groupId>com.empresa</groupId>
                            <artifactId>web</artifactId>
                            <contextRoot>/app</contextRoot>
                        </webModule>
                    </modules>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
EOF

cat <<'EOF' > ear/src/main/application/META-INF/application.xml
<?xml version="1.0" encoding="UTF-8"?>
<application xmlns="http://xmlns.jcp.org/xml/ns/javaee"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/javaee
                                 http://xmlns.jcp.org/xml/ns/javaee/application_7.xsd"
             version="7">

    <display-name>Projeto EAR</display-name>

    <module>
        <web>
            <web-uri>web-1.0.0.war</web-uri>
            <context-root>/app</context-root>
        </web>
    </module>

    <module>
        <java>negocio-1.0.0.jar</java>
    </module>

    <module>
        <java>batch-1.0.0.jar</java>
    </module>

    <library-directory>lib</library-directory>
</application>
EOF

# ----------------------------------------------------------------------
# 6. Copia batch-context.xml para o classpath do WAR
# ----------------------------------------------------------------------
cp batch/src/main/resources/batch-context.xml web/src/main/resources/

# ----------------------------------------------------------------------
# 7. Finalização
# ----------------------------------------------------------------------
echo ""
echo "Projeto criado com sucesso em: $ROOT_DIR"
echo ""
echo "Comandos úteis:"
echo "  cd $ROOT_DIR"
echo "  mvn clean install"
echo ""
echo "  # Jetty Embedded"
echo "  cd web && mvn jetty:run"
echo "  Acesse: http://localhost:8080/app/run-batch"
echo ""
echo "  # Teste rápido"
echo "  curl http://localhost:8080/app/run-batch"
echo ""
echo "  # Batch standalone"
echo "  java -cp batch/target/batch-1.0.0.jar:negocio/target/negocio-1.0.0.jar com.empresa.batch.Launcher"
echo ""
echo "  # EAR gerado"
echo "  ear/target/projeto-ear-1.0.0.ear"
