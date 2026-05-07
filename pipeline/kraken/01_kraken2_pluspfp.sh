#!/usr/bin/bash -l
#SBATCH -N 1 -n 1 -c 8 --mem 256gb -J pluspfp.kraken --out logs/kraken2_pluspfp.%a.log --time 12:00:00

module load kraken2

SAMPFILE=samples.csv
WORK=working
OUT=results_kraken2
DBBASE=/srv/projects/db/kraken2
KRAKEN2DB=pluspfp
#KRAKEN2DB=k2_core_nt
#KRAKEN2DB=pluspf_20251015
DB=${DBBASE}/${KRAKEN2DB}
mkdir -p $OUT
CPU=2
if [ $SLURM_CPUS_ON_NODE ]; then
  CPU=$SLURM_CPUS_ON_NODE
fi

N=${SLURM_ARRAY_TASK_ID}
if [ -z $N ]; then
  N=$1
fi
if [ -z $N ]; then
  echo "cannot run without a number provided either cmdline or --array in sbatch"
  exit
fi

IFS=,
tail -n +2 $SAMPFILE | sed -n ${N}p | while read STRAIN SHOTGUN
do
  R1=$WORK/$STRAIN/${STRAIN}_R1.fq.gz
  R2=$WORK/$STRAIN/${STRAIN}_R2.fq.gz

  if [ ! -f $R1 ]; then
    echo "ERROR: trimmed reads not found for $STRAIN at $R1"
    exit 1
  fi

  mkdir -p $OUT/$STRAIN
  REPORT=$OUT/$STRAIN/${STRAIN}.${KRAKEN2DB}.kraken2.report
  OUTPUT=$OUT/$STRAIN/${STRAIN}.${KRAKEN2DB}.kraken2.out

  if [ ! -s $REPORT ]; then
    kraken2 --db $DB \
      --threads $CPU \
      --paired \
      --gzip-compressed \
      --report $REPORT \
      --output $OUTPUT \
      $R1 $R2
  else
    echo "kraken2 already done for $STRAIN, skipping"
  fi
done
