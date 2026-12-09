#!/bin/sh

# Without its payment reports MRD cannot tell paid cycles from unpaid ones and
# pays everything from INITIAL_CYCLE again. Fail instead, unless told this
# empty state is expected (see allow_empty_state in values.yaml).
if [ "${DRY_RUN}" = "false" ] && [ "${ALLOW_EMPTY_STATE}" != "true" ] \
   && ! ls /mrd/reports/*/payments/done/*.csv >/dev/null 2>&1; then
  echo "No payment report under /mrd/reports/*/payments/done: refusing to pay."
  echo "MRD would pay every cycle from initial_cycle (${INITIAL_CYCLE}) again."
  echo "Set initial_cycle to the first cycle not yet paid on chain, then"
  echo "allow_empty_state: true for one run."
  exit 1
fi

if [ "${DRY_RUN}" == "false" ]; then
  dry_run_arg=""
else
  dry_run_arg="--dry_run"
fi
python src/main.py \
  -M 2 \
  --reward_data_provider ${REWARD_DATA_PROVIDER} \
  --node_endpoint ${MAVRYK_NODE_ADDR} \
  --base_directory /mrd \
  --signer_endpoint ${SIGNER_ADDR} \
  --initial_cycle ${INITIAL_CYCLE} \
  -N ${NETWORK} \
  ${EXTRA_MRD_ARGS} \
  ${dry_run_arg}
