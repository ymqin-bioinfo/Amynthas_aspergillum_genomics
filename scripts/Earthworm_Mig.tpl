//Parameters for the coalescence simulation program : fastsimcoal.exe
4 samples to simulate :
//Population effective sizes (number of genes)
NPOP0
NPOP1
NPOP2
NPOP3
//Sample sizes
4
18
28
34
//Growth rates
0
0
0
0
//Number of migration matrices : 2
2
//Matrix 0
0 0 0 0
0 0 0 M13
0 0 0 0
0 M31 0 0
//Matrix 1
0 0 0 0
0 0 0 0
0 0 0 0
0 0 0 0
//Historical events: time, source, sink, migrants, new size, new growth, matrix index
3 historical events
TDIV1 3 2 1 1 0 1
TDIV2 2 1 1 1 0 1
TDIV3 1 0 1 RESIZE_ANC 0 1
//Number of independent loci [chromosome]
2000000 0
//Per chromosome: Number of linkage blocks
1
//per Block: data type, num loci, rec. rate and mut rate
FREQ 1 0 1.18e-9 OUTEXP
