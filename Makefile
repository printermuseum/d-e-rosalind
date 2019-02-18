bom: wiki/bill-of-materials.md

wiki/bill-of-materials.md : config/bill-of-materials.org
	php config/generate-bom.php | pandoc -f org -o wiki/bill-of-materials.md

.PHONY: bom