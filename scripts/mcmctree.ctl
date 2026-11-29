	seed = -1
       seqfile = ./seqfile.phy
      treefile = ./treefile.nwk
      mcmcfile = mcmc.txt
       outfile = out.txt

         ndata = 586
       seqtype = 0         * 0: nucleotides
       usedata = 1         * 第一次运行设为 1，第二次设为 2
         clock = 2         * 独立速率模型
       RootAge = '<6.0'    * 必须包含你树文件中最古老的校准点

         model = 4         * HKY85
         alpha = 0.5       * 建议设为 0.5
         ncatG = 5

     cleandata = 0         * 是否移除 Gap

       BDparas = 1 1 0.1
   kappa_gamma = 6 2
   alpha_gamma = 1 1

   rgene_gamma = 2 20 1
  sigma2_gamma = 1 10 1

      finetune = 1: .1 .1 .1 .1 .1 .1

         print = 1
        burnin = 2000      * 增加以保证平稳
      sampfreq = 10        * 增加采样间隔
       nsample = 20000     * 增加采样总数
