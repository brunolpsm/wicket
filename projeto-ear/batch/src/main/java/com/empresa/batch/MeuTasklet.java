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
