package policies

import (
	"encoding/json"
	"strings"
)

type Statement struct {
	Effect   string          `json:"Effect"`
	Action   interface{}     `json:"Action"` // Can be string or []string
	Resource interface{}     `json:"Resource"` // Can be string or []string
}

type Policy struct {
	Version   string      `json:"Version"`
	Statement []Statement `json:"Statement"`
}

func (p *Policy) IsAllowed(action string, resource string) bool {
	allowed := false
	for _, stmt := range p.Statement {
		if matchAction(stmt.Action, action) && matchResource(stmt.Resource, resource) {
			if stmt.Effect == "Deny" {
				return false
			}
			if stmt.Effect == "Allow" {
				allowed = true
			}
		}
	}
	return allowed
}

func matchAction(actionPattern interface{}, action string) bool {
	return matchPattern(actionPattern, action)
}

func matchResource(resourcePattern interface{}, resource string) bool {
	return matchPattern(resourcePattern, resource)
}

func matchPattern(pattern interface{}, target string) bool {
	switch p := pattern.(type) {
	case string:
		return compare(p, target)
	case []interface{}:
		for _, v := range p {
			if s, ok := v.(string); ok {
				if compare(s, target) {
					return true
				}
			}
		}
	}
	return false
}

func compare(pattern string, target string) bool {
	if pattern == "*" {
		return true
	}
	if strings.HasSuffix(pattern, "*") {
		return strings.HasPrefix(target, strings.TrimSuffix(pattern, "*"))
	}
	return pattern == target
}
