using System;
using System.Collections.Generic;
using System.Linq;

namespace BSTU.Results.Collection
{
	public record ResultItem(int Id, string Value);

	public class ResultService : IResultService
    {
        private readonly string _filePath;

        public ResultService(string filePath) => _filePath = filePath;

        public List<ResultItem> GetAll()
        {
            return JsonLockService.ReadAll(_filePath);
        }

        public ResultItem? GetById(int id)
        {
            var items = JsonLockService.ReadAll(_filePath);
            return items.FirstOrDefault(item => item.Id == id);
        }

        public ResultItem Add(string value)
        {
            return JsonLockService.Modify(_filePath, document =>
            {
                var item = new ResultItem(++document.LastId, value);
                document.Items.Add(item);
                return item;
            });
        }

        public ResultItem? Update(int id, string value)
        {
            return JsonLockService.Modify(_filePath, document =>
            {
                var index = document.Items.FindIndex(item => item.Id == id);
                if (index == -1) return null;

                var updated = new ResultItem(id, value);
                document.Items[index] = updated;
                return updated;
            });
        }

        public ResultItem? Delete(int id)
        {
            return JsonLockService.Modify(_filePath, document =>
            {
                var index = document.Items.FindIndex(item => item.Id == id);
                if (index == -1) return null;

                var deleted = document.Items[index];
                document.Items.RemoveAt(index);
                return deleted;
            });
        }
    }
}
