package policies

import (
	"encoding/json"
	"testing"
)

func TestPolicyEvaluation(t *testing.T) {
	policyJSON := `{
		"Version": "2012-10-17",
		"Statement": [
			{
				"Effect": "Allow",
				"Action": "s3:List*",
				"Resource": "*"
			},
			{
				"Effect": "Deny",
				"Action": "s3:DeleteBucket",
				"Resource": "arn:aws:s3:::prod-*"
			}
		]
	}`

	var p Policy
	if err := json.Unmarshal([]byte(policyJSON), &p); err != nil {
		t.Fatal(err)
	}

	tests := []struct {
		action   string
		resource string
		expected bool
	}{
		{"s3:ListBuckets", "arn:aws:s3:::my-bucket", true},
		{"s3:GetObject", "arn:aws:s3:::my-bucket", false},
		{"s3:DeleteBucket", "arn:aws:s3:::my-bucket", true},
		{"s3:DeleteBucket", "arn:aws:s3:::prod-bucket", false},
	}

	for _, tt := range tests {
		result := p.IsAllowed(tt.action, tt.resource)
		if result != tt.expected {
			t.Errorf("Action %s, Resource %s: expected %v, got %v", tt.action, tt.resource, tt.expected, result)
		}
	}
}
