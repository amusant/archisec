
PWD=$(shell pwd)
CMD=zsh
DOCKER_PORT?=3000
DOCKERFILE=$(PWD)/mk/docker/ubuntu-20.04.dk
DOCKER_WORKDIR?=$(PWD)

DOCKER_BUILD_FLAG= --build-arg USER_ID=$(shell id -u $(USER)) \
--build-arg GROUP_ID=$(shell id -g $(USER)) --tag archisec --build-arg USERNAME=$(USER)

#-p $(DOCKER_PORT):$(DOCKER_PORT) 
DOCKER_FLAGS= --name archisec \
 -w $(DOCKER_WORKDIR) -v $(PWD):$(DOCKER_WORKDIR) \
 -u $(shell id -u $(USER)):$(shell id -g $(USER))
# -v /etc/passwd:/etc/passwd:ro -v /etc/group:/etc/group:ro 

DOCKER_EXEC_FLAGS= -w $(DOCKER_WORKDIR)\
 -u $(shell id -u $(USER)):$(shell id -g $(USER))

.default: archisec-docker

archisec-docker-build:
	$$(docker build  -f $(DOCKERFILE) $(DOCKER_BUILD_FLAG) .)
archisec-docker:
	docker run $(DOCKER_FLAGS) -it $$(docker build -q -f $(DOCKERFILE)  $(DOCKER_BUILD_FLAG) .)  $(CMD)

archisec-docker-%:
	docker run $(DOCKER_FLAGS) -it $$(docker build -q -f $(DOCKERFILE)  $(DOCKER_BUILD_FLAG) .)  $*

archisec-docker-exec-%:
	docker exec $(DOCKER_EXEC_FLAGS) -it $$( docker ps | grep archisec | cut -d' ' -f1 )   $*