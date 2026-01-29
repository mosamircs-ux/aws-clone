package s3

import (
	"database/sql"
	"time"

	"github.com/aws-clone/aws-clone/pkg/models"
)

type Service struct {
	db *sql.DB
}

func NewService(db *sql.DB) *Service {
	return &Service{db: db}
}

func (s *Service) CreateBucket(ownerID int, name string, region string) (*models.Bucket, error) {
	bucket := &models.Bucket{
		Name:       name,
		OwnerID:    ownerID,
		Region:     region,
		CreateDate: time.Now(),
	}

	query := `INSERT INTO buckets (name, owner_id, region, created_at) 
			  VALUES ($1, $2, $3, $4) RETURNING id`
	err := s.db.QueryRow(query, bucket.Name, bucket.OwnerID, bucket.Region, bucket.CreateDate).Scan(&bucket.ID)
	if err != nil {
		return nil, err
	}

	return bucket, nil
}
