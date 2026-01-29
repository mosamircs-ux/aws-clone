package models

import "time"

type Bucket struct {
	ID         int       `json:"-"`
	Name       string    `json:"Name"`
	OwnerID    int       `json:"-"`
	Region     string    `json:"Region"`
	CreateDate time.Time `json:"CreationDate"`
}

type S3Object struct {
	Key          string    `json:"Key"`
	LastModified time.Time `json:"LastModified"`
	ETag         string    `json:"ETag"`
	Size         int64     `json:"Size"`
	StorageClass string    `json:"StorageClass"`
}
