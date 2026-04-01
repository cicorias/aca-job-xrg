FROM mcr.microsoft.com/cbl-mariner/base/core:2.0

RUN echo "=== Container App Job: Cross-Resource-Group Test ===" && \
    echo "This image is intentionally minimal." && \
    echo "The job uses mcr.microsoft.com/k8se/quickstart-jobs:latest by default."

# The quickstart-jobs image is used directly in the Bicep.
# This Dockerfile exists so azd recognises the service and can build/push
# a custom image if you want to extend the job later.

COPY run.sh /run.sh
RUN chmod +x /run.sh

CMD ["/run.sh"]
