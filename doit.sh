#!/bin/bash
set -e
cd /usr/local/src/analogue/genesis

git_reset() {
	git checkout -q -f \
		src/fpga/apf/build_id.mif \
		src/fpga/output_files/ \
		dist/Cores/ericlewis.Genesis/bitstream.rbf_r
}

main() {
	set -x -o pipefail

	git_reset
	find -uid 0 -exec sudo chown vapier:vapier {} +
	rm -rf \
		/mnt/chromeos/MyFiles/Downloads/vapier.Genesis \
		/mnt/chromeos/MyFiles/Downloads/bitstream*.rbf*

	pushd src/fpga >/dev/null
	docker run --rm -v .:/build raetro/quartus:21.1 quartus_sh --flow compile ap_core \
		|& ts -s \
		|& grep --color=always -E \
			-e '.*Error.*' \
			-e '.* ([1-9]|[0-9]{2,}+) error.*' \
			-e ^
	popd >/dev/null

	src/fpga/output_files/reverse_bits.py \
		src/fpga/output_files/ap_core.rbf \
		dist/Cores/ericlewis.Genesis/bitstream.rbf_r
	rsync -av dist/Cores/ericlewis.Genesis/ /mnt/chromeos/MyFiles/Downloads/vapier.Genesis/

	git_reset
	find -uid 0 -exec sudo chown vapier:vapier {} +
}
main "$@"
