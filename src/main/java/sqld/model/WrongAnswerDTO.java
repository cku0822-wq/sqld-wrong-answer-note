package sqld.model;

import java.io.Serializable;
import java.sql.Timestamp;

public class WrongAnswerDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private int unitId;
    private String problemSummary;
    private String myAnswer;
    private String correctAnswer;
    private String explanation;
    private int importance;
    private Timestamp regDate;

    public WrongAnswerDTO() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getUnitId() { return unitId; }
    public void setUnitId(int unitId) { this.unitId = unitId; }
    public String getProblemSummary() { return problemSummary; }
    public void setProblemSummary(String problemSummary) { this.problemSummary = problemSummary; }
    public String getMyAnswer() { return myAnswer; }
    public void setMyAnswer(String myAnswer) { this.myAnswer = myAnswer; }
    public String getCorrectAnswer() { return correctAnswer; }
    public void setCorrectAnswer(String correctAnswer) { this.correctAnswer = correctAnswer; }
    public String getExplanation() { return explanation; }
    public void setExplanation(String explanation) { this.explanation = explanation; }
    public int getImportance() { return importance; }
    public void setImportance(int importance) { this.importance = importance; }
    public Timestamp getRegDate() { return regDate; }
    public void setRegDate(Timestamp regDate) { this.regDate = regDate; }
}