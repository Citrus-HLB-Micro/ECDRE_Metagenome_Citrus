#!/usr/bin/bash -l
#SBATCH -p short -N 1 -n 1 -c 1 --mem 4gb --out logs/bracken.log --time 2:00:00

module load bracken

SAMPFILE=samples.csv
IN=results_kraken2
OUT=results_bracken
DBBASE=/srv/projects/db/kraken2
KRAKEN2DB=k2_core_nt
KRAKEN2DB=pluspfp
# Read length should match library; adjust if different
READ_LEN=150

mkdir -p $OUT
for KRAKEN2DB in pluspfp pluspf_20251015
do
    DB=${DBBASE}/${KRAKEN2DB}

    tail -n +2 $SAMPFILE | while IFS=, read STRAIN SHOTGUN
    do
	REPORT=$IN/$STRAIN/${STRAIN}.${KRAKEN2DB}.kraken2.report

	if [ ! -s $REPORT ]; then
	    echo "ERROR: kraken2 report not found for $STRAIN at $REPORT"
	    continue
	fi

	mkdir -p $OUT/$STRAIN

	for LEVEL in S G F P; do
	    OUTFILE=$OUT/$STRAIN/${STRAIN}.${KRAKEN2DB}.bracken.${LEVEL}.tsv
	    if [ ! -s $OUTFILE ]; then
		bracken -d $DB \
			-i $REPORT \
			-o $OUTFILE \
			-r $READ_LEN \
			-l $LEVEL \
			-t 10
	    else
		echo "bracken level $LEVEL already done for $STRAIN, skipping"
	    fi
	done
    done
done
