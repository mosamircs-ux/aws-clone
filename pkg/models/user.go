package models

import "time"

type User struct {
	ID           int       `json:"-"`
	ARN          string    `json:"Arn"`
	UserName     string    `json:"UserName"`
	AccountID    int       `json:"-"`
	PasswordHash string    `json:"-"`
	CreateDate   time.Time `json:"CreateDate"`
}

type AccessKey struct {
	ID              int       `json:"-"`
	UserID          int       `json:"-"`
	AccessKeyID     string    `json:"AccessKeyId"`
	SecretAccessKey string    `json:"SecretAccessKey,omitempty"`
	Status          string    `json:"Status"`
	CreateDate      time.Time `json:"CreateDate"`
}
