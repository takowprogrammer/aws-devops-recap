#!/bin/bash
echo "To run terraform:"
echo "docker compose -f tools/docker-compose.yml run --rm tools 'terraform version'"
echo ""
echo "To run aws cli:"
echo "docker compose -f tools/docker-compose.yml run --rm tools 'aws --version'"
