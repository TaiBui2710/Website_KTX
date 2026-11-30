package model.bean;

import java.time.LocalDateTime;

public class Post {
    private int id;
    private String title;
    private String content;
    private String category;
    private String fileUrl;
    private boolean published;
    private int authorId;
    private LocalDateTime createdAt;
    private String authorName;

    public int getId() {
        return id;
    }
    public void setId(int id) {
        this.id = id;
    }
    public String getTitle() {
        return title;
    }
    public void setTitle(String title) {
        this.title = title;
    }
    public String getContent() {
        return content;
    }
    public void setContent(String content) {
        this.content = content;
    }
    public String getCategory() {
        return category;
    }
    public void setCategory(String category) {
        this.category = category;
    }
    public String getFileUrl() {
        return fileUrl;
    }
    public void setFileUrl(String fileUrl) {
        this.fileUrl = fileUrl;
    }
    public boolean isPublished() {
        return published;
    }
    public void setPublished(boolean published) {
        this.published = published;
    }
    public int getAuthorId() {
        return authorId;
    }
    public void setAuthorId(int authorId) {
        this.authorId = authorId;
    }
    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
    // bai thuoc trang Bieu mau
    public boolean isForm() {
        return "form".equals(category);
    }
    public String getAuthorName() {
        return authorName;
    }
    public void setAuthorName(String authorName) {
        this.authorName = authorName;
    }

    // ===== THEM (ghep giao dien) =====
    public String getCreatedAtText() {
        return createdAt == null ? "" : util.FormatUtil.date(createdAt.toLocalDate());
    }

    public String getCategoryLabel() {
        if ("news".equals(category)) return "Tin tức";
        if ("notice".equals(category)) return "Thông báo";
        if ("rule".equals(category)) return "Nội quy";
        if ("form".equals(category)) return "Biểu mẫu";
        return category;
    }
}
