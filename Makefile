include .env

# Start registry
up:
	docker compose up -d

# Stop registry
down:
	docker compose down

# Create auth credentials
auth:
	mkdir -p auth
	docker run --rm --entrypoint htpasswd httpd:2 -Bbn $(REGISTRY_USERNAME) $(REGISTRY_PASSWORD) > auth/htpasswd

# Generate self-signed TLS cert (optional)
cert:
	mkdir -p certs
	openssl req -x509 -newkey rsa:4096 -days 365 -nodes \
		-keyout certs/domain.key -out certs/domain.crt \
		-subj "/CN=$(REGISTRY_HOST)"

# Build base image
build-base:
	docker build -f docker/base.Dockerfile -t localhost:5001/microservice-base:1.0 .

# Push base image
push-base:
	docker push $(REGISTRY_HOST):$(REGISTRY_PORT)/microservice-base:1.0

# List repositories in registry
list-repos:
	curl -s http://$(REGISTRY_HOST):$(REGISTRY_PORT)/v2/_catalog | jq .

# List tags for base image
list-tags:
	curl -s http://$(REGISTRY_HOST):$(REGISTRY_PORT)/v2/microservice-base/tags/list | jq .
