package iam

import (
	"testing"
	"github.com/aws-clone/aws-clone/pkg/utils"
)

func TestGenerateAccessKey(t *testing.T) {
	key := utils.GenerateAccessKeyID()
	if len(key) != 20 {
		t.Errorf("Expected key length 20, got %d", len(key))
	}
	if key[:4] != "AKIA" {
		t.Errorf("Expected key to start with AKIA, got %s", key[:4])
	}
}

func TestGenerateSecretKey(t *testing.T) {
	secret := utils.GenerateSecretAccessKey()
	if len(secret) == 0 {
		t.Error("Expected non-empty secret")
	}
}
