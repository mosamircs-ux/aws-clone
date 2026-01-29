package iam

import (
	"database/sql"
	"fmt"
	"time"

	"github.com/aws-clone/aws-clone/pkg/models"
	"github.com/aws-clone/aws-clone/pkg/utils"
)

type Service struct {
	db *sql.DB
}

func NewService(db *sql.DB) *Service {
	return &Service{db: db}
}

func (s *Service) CreateUser(username string, accountID int) (*models.User, error) {
	arn := fmt.Sprintf("arn:aws:iam::%d:user/%s", accountID, username)
	now := time.Now()

	user := &models.User{
		ARN:        arn,
		UserName:   username,
		AccountID:  accountID,
		CreateDate: now,
	}

	query := `INSERT INTO users (arn, username, account_id, created_at) 
			  VALUES ($1, $2, $3, $4) RETURNING id`
	err := s.db.QueryRow(query, user.ARN, user.UserName, user.AccountID, user.CreateDate).Scan(&user.ID)
	if err != nil {
		return nil, err
	}

	return user, nil
}
func (s *Service) ListUsers() ([]models.User, error) {
	query := `SELECT id, arn, username, account_id, created_at FROM users`
	rows, err := s.db.Query(query)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var users []models.User
	for rows.Next() {
		var u models.User
		if err := rows.Scan(&u.ID, &u.ARN, &u.UserName, &u.AccountID, &u.CreateDate); err != nil {
			return nil, err
		}
		users = append(users, u)
	}
	return users, nil
}

func (s *Service) CreateAccessKey(userID int) (*models.AccessKey, error) {
	key := &models.AccessKey{
		UserID:          userID,
		AccessKeyID:     utils.GenerateAccessKeyID(),
		SecretAccessKey: utils.GenerateSecretAccessKey(),
		Status:          "Active",
		CreateDate:      time.Now(),
	}

	query := `INSERT INTO access_keys (user_id, access_key_id, secret_access_key, status, created_at) 
			  VALUES ($1, $2, $3, $4, $5) RETURNING id`
	// Note: In a real app, we'd hash the secret or encrypt it.
	err := s.db.QueryRow(query, key.UserID, key.AccessKeyID, key.SecretAccessKey, key.Status, key.CreateDate).Scan(&key.ID)
	if err != nil {
		return nil, err
	}

	return key, nil
}
