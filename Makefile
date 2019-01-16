bom: wiki/bill-of-materials.md

wiki/bill-of-materials.md : bill-of-materials.org
	php generate-bom.php | pandoc -f org -o wiki/bill-of-materials.md

.PHONY: bom