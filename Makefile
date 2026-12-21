.PHONY: all docker

# Allow overriding the repo and tag name
DOCKER_NAME ?= ocode
DOCKER_TAG  ?= 1

all: docker

docker:
	uid=$$(id | awk '{split($$1, tmp, "[=(),]"); print(tmp[2]);}'); \
	gid=$$(id | awk '{split($$2, tmp, "[=(),]"); print(tmp[2]);}'); \
	https_proxy=$$(if [ -n "$$OPENCODE_PROXY" ]; then echo "https_proxy=$$OPENCODE_PROXY" ; else echo ""; fi); \
	env_proxy=$$(if [ -n "$$OPENCODE_PROXY" ]; then echo "$$OPENCODE_PROXY" ; else echo ""; fi); \
	cp Dockerfile.in Dockerfile; \
	sed -i "s|___uid|$${uid}|gi" Dockerfile; \
	sed -i "s|___gid|$${gid}|gi" Dockerfile; \
	sed -i "s|___https_proxy|$${https_proxy}|gi" Dockerfile; \
	sed -i "s|___env_proxy|$${env_proxy}|gi" Dockerfile; \
	docker build --network host -t "${DOCKER_NAME}:${DOCKER_TAG}" .

start:
	mkdir -p ${HOME}/ai/.config; \
	mkdir -p ${HOME}/ai/workspace; \
	docker run -it --name oc --rm --privileged --network bridge \
	--dns $$(if [ -n "$$DNS_SERVER" ]; then echo "$$DNS_SERVER" ; else echo "8.8.8.8"; fi) \
	-v ${PWD}/.config:/home/opencoded/.config \
	-v ${PWD}/.local:/home/opencoded/.local \
	-v ${PWD}/workspace:/workspace \
	"${DOCKER_NAME}:${DOCKER_TAG}"
