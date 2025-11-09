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
