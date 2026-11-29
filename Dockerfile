FROM ortussolutions/commandbox:jdk21

# Copy the server.json into the image so that CommandBox can pre-install the desired
# ColdFusion engine during the Docker build. This removes the need to evaluate the server
# settings and download the engine on every subsequent container start.
COPY ./server.json /app/server.json
RUN export FINALIZE_STARTUP=true && \
	$BUILD_DIR/run.sh && \
	unset FINALIZE_STARTUP
